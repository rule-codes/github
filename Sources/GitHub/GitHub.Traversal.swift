public import Operation
public import Operation_Walk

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

        case .rejected:
            guard positions[element.id] == nil else { return element.id }
            positions[element.id] = elements.endIndex
            elements.append(element)
        }
        return nil
    }
}
extension GitHub.Traversal {
    public static func walk<O: Operation.Operable>(
        _ owner: O.Owner,
        _ operation: O.Type,
        from first: O.Output.Input,
        limit: Operation.Walk.Limit,
        duplicate: Duplicate = .preserve,
        order: Order<O.Output.Element> = .server
    ) async throws(Either<Async.Lifecycle.Error, Either<O.Failure, GitHub.Traversal.Error>>) -> [O.Output.Element]
    where
        O.Output: Operation.Page,
        O.Input: Operation.Unary,
        O.Input.Field == O.Output.Input,
        O.Output.Input: Hashable,
        O.Output.Element: Identifiable
    {
        guard !Task<Never, Never>.isCancelled else { throw .left(.cancelled) }
        let read: [O.Output.Element]
        do throws(Either<O.Failure, Operation.Walk.Error>) {
            read = try await O.walk(on: owner, from: first, limit: limit)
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
