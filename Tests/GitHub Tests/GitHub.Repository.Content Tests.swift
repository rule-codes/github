import Tagged
import Testing

@testable import GitHub

enum `GitHub.Repository.Content Tests` {
    typealias Client = GitHub.Repository.Content.Client
    typealias Content = GitHub.Repository.Content
    typealias Entry = GitHub.Repository.Entry
    typealias Failure = GitHub.Repository.Fixture.Failure
    typealias Path = GitHub.Repository.Path
}

extension `GitHub.Repository.Content Tests` {
    @Suite("`GitHub.Repository.Content Tests`.Unit")
    struct Unit {
        @Test
        func `The request retains the provider content path`() throws {
            let path = try #require(Path(segments: ["Sources", "Package.swift"]))
            let content = Content(organization: .init("swift-institute"), repository: .init("Workspace"), path: path)

            #expect(content.path.segments == ["Sources", "Package.swift"])
        }

        @Test
        func `Content paths are nonempty relative segment sequences`() {
            #expect(Path(segments: []) == nil)
            #expect(Path(segments: [""]) == nil)
            #expect(Path(segments: [".."]) == nil)
            #expect(Path(segments: ["Package.swift"])?.segments == ["Package.swift"])
        }

        @Test
        func `Provider content kinds retain their wire spellings`() {
            #expect(Entry(rawValue: "dir") == .directory)
            #expect(Entry(rawValue: "file") == .file)
            #expect(Entry(rawValue: "symlink") == .symbolicLink)
            #expect(Entry(rawValue: "submodule") == .submodule)
        }

        @Test
        func `The client preserves present and absent provider content`() async throws {
            let client = Client<Failure> { content in
                content.repository.underlying == "swift-package" ? .file : nil
            }

            #expect(try await client.get(self.content("swift-package")) == .file)
            #expect(try await client.get(self.content("not-a-package")) == nil)
        }

        @Test
        func `The client preserves typed failures`() async {
            let client = Client<Failure> { (_: Content) async throws(Failure) -> Entry? in
                throw .unexpected
            }

            await #expect(throws: Failure.unexpected) {
                try await client.get(content("swift-package"))
            }
        }

        private func content(_ repository: String) throws(Failure) -> Content {
            guard let path = Path(segments: ["Package.swift"]) else { throw .unexpected }
            return .init(organization: .init("swift-compositions"), repository: .init(repository), path: path)
        }
    }
}
