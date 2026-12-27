// SPDX-License-Identifier: Apache-2.0
public import FoundationEssentials
import Glibc

// Provider ownership and callback reads follow memo U14 and U22–U29.
public final class CGDataProvider: Hashable {
    private let read: () -> Data?
    private let release: () -> Void
    /// The data object the provider was made of, which it retains and reads at each use.
    private let object: CFData?
    private let suppliedInfo: UnsafeMutableRawPointer?
    private let internalInfo: Bool
    internal var length: Int? { object.map { $0.nashiLength } ?? fixedLength }
    private let fixedLength: Int?
    internal var imageOwners = 0
    private let deferReleaseOnRead: Bool
    internal private(set) var hasFixedBytes = false
    public var info: UnsafeMutableRawPointer? {
        internalInfo ? Unmanaged.passUnretained(self).toOpaque() : suppliedInfo
    }
    public var data: CFData? {
        if let object { return object }
        return read().map { retained(CFData.nashiCopy(of: $0)) }
    }
    /// The bytes as they are now.
    package var nashiBytes: Data? {
        if let object { return object.nashiData }
        return read().map { retained($0) }
    }
    private func retained<Result>(_ result: Result) -> Result {
        // Memo U23 and U25: successful standalone pointer reads hold the provider
        // until the enclosing autorelease pool drains. Images own the source themselves.
        if deferReleaseOnRead, imageOwners == 0 {
            _ = Unmanaged.passRetained(self).autorelease()
        }
        return result
    }
    private init(length: Int?, info: UnsafeMutableRawPointer?, internalInfo: Bool, deferReleaseOnRead: Bool = false, object: CFData? = nil, read: @escaping () -> Data?, release: @escaping () -> Void = {}) {
        self.fixedLength = length
        self.object = object
        self.suppliedInfo = info
        self.internalInfo = internalInfo
        self.deferReleaseOnRead = deferReleaseOnRead
        self.read = read
        self.release = release
    }
    deinit { release() }
    public static func == (lhs: CGDataProvider, rhs: CGDataProvider) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
    public convenience init?(data: CFData) {
        guard data.nashiLength > 0 else { return nil }
        self.init(length: nil, info: nil, internalInfo: true, object: data, read: { nil })
    }
    package convenience init?(bytes data: Data) {
        guard !data.isEmpty else { return nil }
        // Data slices can retain their original indices, while provider bytes start at zero.
        let bytes = data.startIndex == 0 ? data : data.withUnsafeBytes { Data($0) }
        self.init(length: bytes.count, info: nil, internalInfo: true, read: { bytes })
        hasFixedBytes = true
    }
    public convenience init?(dataInfo: UnsafeMutableRawPointer?, data: UnsafeRawPointer, size: Int, releaseData: @escaping CGDataProviderReleaseDataCallback) {
        guard size > 0 else { return nil }
        self.init(length: size, info: dataInfo, internalInfo: true, deferReleaseOnRead: true,
                  read: { Data(bytes: data, count: size) }, release: { releaseData(dataInfo, data, size) })
    }
    public convenience init?(filename: UnsafePointer<CChar>) {
        guard let file = fopen(filename, "rb") else { return nil }
        defer { fclose(file) }
        var status = stat()
        guard fstat(fileno(file), &status) == 0, status.st_mode & S_IFMT == S_IFREG, status.st_size > 0 else { return nil }
        var bytes = Data(count: Int(status.st_size))
        let count = bytes.withUnsafeMutableBytes { fread($0.baseAddress!, 1, $0.count, file) }
        guard count == bytes.count else { return nil }
        self.init(bytes: bytes)
    }
    public convenience init?(url: CFURL) {
        guard url.isFileURL else { return nil }
        let path = url.path
        guard let provider = path.withCString({ CGDataProvider(filename: $0) }), let data = provider.nashiBytes else { return nil }
        self.init(bytes: data)
    }
    public convenience init?(directInfo: UnsafeMutableRawPointer?, size: off_t, callbacks: UnsafePointer<CGDataProviderDirectCallbacks>) {
        let cb = callbacks.pointee
        guard size >= 0, cb.version == 0, cb.getBytePointer != nil || cb.getBytesAtPosition != nil else { return nil }
        var pointer: UnsafeRawPointer?
        self.init(length: Int(size), info: directInfo, internalInfo: false, deferReleaseOnRead: cb.getBytePointer != nil, read: {
            if let get = cb.getBytePointer {
                for _ in 0..<3 where pointer == nil { pointer = get(directInfo) }
                return pointer.map { Data(bytes: $0, count: Int(size)) }
            }
            guard let get = cb.getBytesAtPosition else { return nil }
            var result = Data(count: Int(size))
            let read = result.withUnsafeMutableBytes { buffer -> Int in
                var offset = 0
                while offset < buffer.count {
                    let count = get(directInfo, buffer.baseAddress!.advanced(by: offset), off_t(offset), buffer.count - offset)
                    guard count > 0, count <= buffer.count - offset else { break }
                    offset += count
                }
                return offset
            }
            result.count = read
            return result
        }, release: {
            if let pointer { cb.releaseBytePointer?(directInfo, pointer) }
            cb.releaseInfo?(directInfo)
        })
    }
    public convenience init?(sequentialInfo: UnsafeMutableRawPointer?, callbacks: UnsafePointer<CGDataProviderSequentialCallbacks>) {
        let cb = callbacks.pointee
        guard cb.version == 0, let get = cb.getBytes else { return nil }
        let read = { () -> Data? in
            cb.rewind?(sequentialInfo)
            defer { cb.rewind?(sequentialInfo) }
            var result = Data()
            let buffer = UnsafeMutableRawPointer.allocate(byteCount: 65536, alignment: 1)
            defer { buffer.deallocate() }
            var remaining = 65536
            while true {
                let count = get(sequentialInfo, buffer, remaining)
                guard count > 0, count <= remaining else { break }
                result.append(buffer.assumingMemoryBound(to: UInt8.self), count: count)
                remaining -= count
                if remaining == 0 { remaining = 65536 }
            }
            return result.isEmpty ? nil : result
        }
        if cb.rewind == nil {
            let bytes = read()
            cb.releaseInfo?(sequentialInfo)
            guard let bytes else { return nil }
            self.init(bytes: bytes)
        } else {
            self.init(length: nil, info: sequentialInfo, internalInfo: false, read: read, release: { cb.releaseInfo?(sequentialInfo) })
        }
    }
}
