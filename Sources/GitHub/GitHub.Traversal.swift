public import Interface
public import Interface_Walk
public import Operation

extension GitHub {
    public enum Traversal: Sendable {}
}

extension GitHub.Traversal {
    static func absorb<Element: Identifiable>(
        _ element: Element,
        into elements: inout [Element],
        positions: inout [Element.ID: Int],
        duplicate: Duplicate
    ) -> Element.ID? {
        switch duplicate {
        case .preserve:
            elements.append(element)

        case .first:
            guard positions[element.id] == nil else { return nil }
            positions[element.id] = elements.endIndex
            elements.append(element)

        case .last:
            if let index = positions[element.id] {
                elements[index] = element
            } else {
                positions[element.id] = elements.endIndex
                elements.append(element)
            }

        case .reject:
            guard positions[element.id] == nil else { return element.id }
            positions[element.id] = elements.endIndex
            elements.append(element)
        }
        return nil
    }
}
extension GitHub.Traversal {
    static func walk<Request: Hashable & Sendable, Element>(
        from request: Request,
        limit: Limit,
        page: (Request) async throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) -> Page<Request, Element>,
        absorb: (Element, inout [Element]) throws(GitHub.Traversal.Error) -> Void
    ) async throws(Either<Async.Lifecycle.Error, GitHub.Traversal.Error>) -> [Element] {
        var elements: [Element] = []
        var requests: Set<Request> = []
        var current: Request? = request
        var pages: UInt = 0

        while let request = current {
            guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }

            guard pages < limit.pages else { throw .right(.pages) }
            guard requests.insert(request).inserted else { throw .right(.cycle) }

            let read: Page<Request, Element>
            do throws(Either<Async.Lifecycle.Error, GitHub.Page.Error>) {
                read = try await page(request)
            } catch {
                switch error {
                case .left(let error): throw .left(error)
                case .right(let error): throw .right(.page(error))
                }
            }

            guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
            pages += 1

            for element in read.elements {
                do throws(GitHub.Traversal.Error) {
                    try absorb(element, &elements)
                } catch {
                    throw .right(error)
                }
                guard UInt(elements.count) <= limit.items else { throw .right(.items) }
            }

            current = read.next
        }

        return elements
    }
}

extension GitHub.Traversal {
    public static func walk<Owner: Interface.Structured, O: Interface.Operation.Asynchronous>(
        _ owner: Owner,
        _ operation: O.Type,
        from first: O.Output.Input,
        limit: Interface.Walk.Limit,
        duplicate: Duplicate = .preserve,
        order: Order<O.Output.Element> = .server
    ) async throws(Either<Async.Lifecycle.Error, Either<O.Failure, GitHub.Traversal.Error>>) -> [O.Output.Element]
    where
        O.Owner == Owner,
        O.Output: Interface.Page,
        O.Input: Operation::Operation.Unary,
        O.Input.Field == O.Output.Input,
        O.Output.Input: Hashable,
        O.Output.Element: Identifiable
    {
        guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
        let read: [O.Output.Element]
        do throws(Either<O.Failure, Interface.Walk.Error>) {
            read = try await owner.walk(operation, from: first, limit: limit)
        } catch {
            guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
            switch error {
            case .left(let failure): throw .right(.left(failure))
            case .right(.cycle): throw .right(.right(.cycle))
            case .right(.items): throw .right(.right(.items))
            case .right(.pages): throw .right(.right(.pages))
            }
        }
        guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }

        var elements: [O.Output.Element] = []
        var positions: [O.Output.Element.ID: Int] = [:]
        for element in read {
            if let repeated = absorb(element, into: &elements, positions: &positions, duplicate: duplicate) {
                throw .right(.right(.repeated("\(repeated)")))
            }
        }
        return order(elements)
    }
}
