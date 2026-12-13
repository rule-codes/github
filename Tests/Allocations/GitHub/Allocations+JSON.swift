#if (os(macOS) || os(Linux)) && !DEBUG
    import JSON

    extension Allocations {
        static func written<Coder: JSON.Coding>(_ value: Coder.Output, by coder: Coder) -> [UInt8] {
            var bytes: [UInt8] = []
            bytes.reserveCapacity(1024)
            do throws(JSON.Error) {
                try coder.serialize(value, into: &bytes)
            } catch {}
            return bytes
        }
    }
#endif
