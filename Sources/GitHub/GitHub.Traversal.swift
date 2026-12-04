extension GitHub {
    /// Following a paged listing from its first page to its last.
    public enum Traversal: Sendable {}
}

extension GitHub.Traversal {
    /// The elements of every page from `request` on, each passed through `absorb`, within `limit`.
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
