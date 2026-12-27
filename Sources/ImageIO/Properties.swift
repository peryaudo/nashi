// SPDX-License-Identifier: Apache-2.0
// The property dictionaries of PNG and JPEG sources (ImageSource memo U50–U56).
import CoreGraphics
internal import CNashiImageCodecs
internal import FoundationEssentials

/// A property dictionary with its nested format dictionaries.
private struct ImageProperties {
    var values: PropertyValues = [:]

    mutating func set(_ key: CFString, _ value: Any, in dictionary: CFString? = nil) {
        guard let dictionary else {
            values[key] = value
            return
        }
        var nested = values[dictionary] as? PropertyValues ?? [:]
        nested[key] = value
        values[dictionary] = nested
    }
}

// The dictionary of the Exif standard's IPTC fields, which has no public constant here.
private let iptcDictionary: CFString = "{IPTC}"
private let srgbProfile = "sRGB IEC61966-2.1"
private let srgbGamma = 45455
private let srgbChromaticities = [31270, 32900, 64000, 33000, 30000, 60000, 15000, 6000]

// MARK: - IPTC

/// The datasets of IPTC records (IIM), as far as the lengths hold; nil for bytes that are not records.
func iimDatasets(_ bytes: [UInt8]) -> [(record: UInt8, dataset: UInt8, value: ArraySlice<UInt8>)]? {
    var result: [(UInt8, UInt8, ArraySlice<UInt8>)] = []
    var offset = 0
    while offset + 5 <= bytes.count {
        let length = Int(bytes[offset + 3]) << 8 | Int(bytes[offset + 4])
        guard bytes[offset] == 0x1c, length <= bytes.count - offset - 5 else { return nil }
        result.append((bytes[offset + 1], bytes[offset + 2], bytes[(offset + 5)..<(offset + 5 + length)]))
        offset += 5 + length
    }
    return result
}

/// The records of an APP13 body whose one resource is the IPTC block.
func app13Records(_ body: [UInt8]) -> [UInt8]? {
    let header = Array("Photoshop 3.0\u{0}8BIM".utf8) + [4, 4, 0, 0]
    guard body.starts(with: header), body.count >= header.count + 4 else { return nil }
    let size = body[header.count..<(header.count + 4)].reduce(0) { $0 << 8 | Int($1) }
    let start = header.count + 4
    guard size <= body.count - start, body.count - start - size <= 1 else { return nil }
    return Array(body[start..<(start + size)])
}

private func addIPTC(_ records: [UInt8], to properties: inout ImageProperties) {
    for (record, dataset, value) in iimDatasets(records) ?? [] where record == 2 {
        let text = String(decoding: value, as: UTF8.self)
        switch dataset {
        case 5: properties.set("ObjectName", text, in: iptcDictionary)
        case 80: properties.set("Byline", [text], in: iptcDictionary)
        case 116: properties.set("CopyrightNotice", text, in: iptcDictionary)
        case 120: properties.set("Caption/Abstract", text, in: iptcDictionary)
        default: break
        }
    }
}

// MARK: - Exif

/// The TIFF structure that holds Exif data: the entries of its directories.
private struct TIFFStructure {
    struct Entry {
        let type: Int
        let count: Int
        let value: ArraySlice<UInt8>
    }
    private let bytes: [UInt8]
    private let little: Bool

    init?(_ bytes: [UInt8]) {
        guard bytes.count >= 8 else { return nil }
        little = bytes.starts(with: "II".utf8)
        guard little || bytes.starts(with: "MM".utf8) else { return nil }
        self.bytes = bytes
        guard unsigned(bytes[2..<4]) == 42 else { return nil }
    }

    private func unsigned(_ field: ArraySlice<UInt8>) -> Int {
        little ? field.reversed().reduce(0) { $0 << 8 | Int($1) } : field.reduce(0) { $0 << 8 | Int($1) }
    }

    var first: [Int: Entry] { directory(at: unsigned(bytes[4..<8])) }

    /// The entries whose values lie wholly inside the data.
    func directory(at offset: Int) -> [Int: Entry] {
        guard offset <= bytes.count - 2 else { return [:] }
        let count = unsigned(bytes[offset..<offset + 2])
        guard count <= (bytes.count - offset - 2) / 12 else { return [:] }
        var entries: [Int: Entry] = [:]
        for start in (0..<count).map({ offset + 2 + 12 * $0 }) {
            let type = unsigned(bytes[start + 2..<start + 4])
            let number = unsigned(bytes[start + 4..<start + 8])
            let unit: Int
            switch type {
            case 1, 2, 7: unit = 1
            case 3: unit = 2
            case 4: unit = 4
            case 5: unit = 8
            default: continue
            }
            let size = number * unit
            let position = size <= 4 ? start + 8 : unsigned(bytes[start + 8..<start + 12])
            guard size <= bytes.count, position <= bytes.count - size else { continue }
            entries[unsigned(bytes[start..<start + 2])] =
                Entry(type: type, count: number, value: bytes[position..<position + size])
        }
        return entries
    }

    /// A single SHORT or LONG.
    func integer(_ entry: Entry?) -> Int? {
        guard let entry, entry.count == 1, entry.type == 3 || entry.type == 4 else { return nil }
        return unsigned(entry.value)
    }

    func rational(_ entry: Entry?) -> Double? {
        guard let entry, entry.count == 1, entry.type == 5 else { return nil }
        let start = entry.value.startIndex
        let denominator = unsigned(entry.value[start + 4..<start + 8])
        guard denominator != 0 else { return nil }
        return Double(unsigned(entry.value[start..<start + 4])) / Double(denominator)
    }

    func text(_ entry: Entry?) -> String? {
        guard let entry, entry.type == 2 else { return nil }
        let text = String(decoding: entry.value.prefix { $0 != 0 }, as: UTF8.self)
        return text.isEmpty ? nil : text
    }

    /// The text of a UserComment in one of its two named codes.
    func userComment(_ entry: Entry?) -> String? {
        guard let entry, entry.type == 7, entry.value.count > 8 else { return nil }
        let code = entry.value.prefix(8), body = Array(entry.value.dropFirst(8))
        if code.elementsEqual("ASCII\0\0\0".utf8) { return String(decoding: body, as: UTF8.self) }
        guard code.elementsEqual("UNICODE\0".utf8) else { return nil }
        let units = (0..<body.count / 2).map { UInt16(truncatingIfNeeded: unsigned(body[(2 * $0)..<(2 * $0 + 2)])) }
        return String(decoding: units, as: UTF16.self)
    }

    /// The raw orientation: a single SHORT of the first directory.
    var orientation: Int? {
        let entry = first[0x112]
        return entry?.type == 3 ? integer(entry) : nil
    }
}

/// An Exif version of four digits, such as "0232" as [2, 3, 2].
private func exifVersion(_ entry: TIFFStructure.Entry?) -> [Int]? {
    guard let entry, entry.value.count == 4 else { return nil }
    let digits = entry.value.compactMap { (48...57).contains($0) ? Int($0) - 48 : nil }
    guard digits.count == 4 else { return nil }
    return [digits[0] * 10 + digits[1], digits[2]] + (digits[3] == 0 ? [] : [digits[3]])
}

private func addExif(_ bytes: [UInt8], to properties: inout ImageProperties) {
    guard let tiff = TIFFStructure(bytes) else { return }
    let first = tiff.first
    let tiffKey = kCGImagePropertyTIFFDictionary, exifKey = kCGImagePropertyExifDictionary
    if var orientation = tiff.orientation {
        // U53: 0 and 9 read as up.
        if !(1...8).contains(orientation) { orientation = 1 }
        properties.set(kCGImagePropertyOrientation, orientation)
        properties.set(kCGImagePropertyTIFFOrientation, orientation, in: tiffKey)
    }
    let x = tiff.rational(first[0x11a]), y = tiff.rational(first[0x11b]), unit = tiff.integer(first[0x128])
    if let x { properties.set(kCGImagePropertyTIFFXResolution, x, in: tiffKey) }
    if let y { properties.set(kCGImagePropertyTIFFYResolution, y, in: tiffKey) }
    if let unit { properties.set(kCGImagePropertyTIFFResolutionUnit, unit, in: tiffKey) }
    // U52: resolutions in inches take the place of the container's density.
    if unit == 2, let x, let y, x > 0, y > 0 {
        properties.set(kCGImagePropertyDPIWidth, x)
        properties.set(kCGImagePropertyDPIHeight, y)
    }
    if let description = tiff.text(first[0x10e]) {
        properties.set("ImageDescription", description, in: tiffKey)
        properties.set("Caption/Abstract", description, in: iptcDictionary)
    }
    if let artist = tiff.text(first[0x13b]) { properties.set("Artist", artist, in: tiffKey) }
    if let copyright = tiff.text(first[0x8298]) { properties.set("Copyright", copyright, in: tiffKey) }
    if let records = first[0x83bb], records.type == 7 { addIPTC(Array(records.value), to: &properties) }
    guard let offset = tiff.integer(first[0x8769]) else { return }
    let exif = tiff.directory(at: offset)
    if let comment = tiff.userComment(exif[0x9286]) { properties.set("UserComment", comment, in: exifKey) }
    if let space = tiff.integer(exif[0xa001]) { properties.set(kCGImagePropertyExifColorSpace, space, in: exifKey) }
    if let width = tiff.integer(exif[0xa002]) { properties.set(kCGImagePropertyExifPixelXDimension, width, in: exifKey) }
    if let height = tiff.integer(exif[0xa003]) { properties.set(kCGImagePropertyExifPixelYDimension, height, in: exifKey) }
    if let version = exifVersion(exif[0x9000]) { properties.set("ExifVersion", version, in: exifKey) }
    if let version = exifVersion(exif[0xa000]) { properties.set("FlashPixVersion", version, in: exifKey) }
    if let components = exif[0x9101], components.type == 7 {
        properties.set("ComponentsConfiguration", components.value.map { Int($0) }, in: exifKey)
    }
}

// MARK: - PNG

struct PNGChunk {
    let kind: String
    let body: [UInt8]
    private let checksum: Int
    var intact: Bool {
        let payload = Array(kind.utf8) + body
        return payload.withUnsafeBufferPointer { nashi_png_chunk_crc($0.baseAddress, $0.count) } == checksum
    }

    /// The whole chunks before the end chunk, without the image data.
    static func all(_ bytes: [UInt8]) -> [PNGChunk] {
        var chunks: [PNGChunk] = []
        var offset = 8
        while offset <= bytes.count - 12 {
            let length = bigEndian(bytes[offset..<offset + 4])
            guard length <= bytes.count - offset - 12 else { break }
            let kind = String(decoding: bytes[offset + 4..<offset + 8], as: UTF8.self)
            if kind == "IEND" { break }
            if kind != "IDAT" && kind != "fdAT" {
                let end = offset + 8 + length
                chunks.append(PNGChunk(kind: kind, body: Array(bytes[offset + 8..<end]),
                                       checksum: bigEndian(bytes[end..<end + 4])))
            }
            offset += length + 12
        }
        return chunks
    }
}

private func bigEndian(_ field: ArraySlice<UInt8>) -> Int {
    field.reduce(0) { $0 << 8 | Int($1) }
}

private func latin1(_ bytes: ArraySlice<UInt8>) -> String {
    String(String.UnicodeScalarView(bytes.map { UnicodeScalar($0) }))
}

private func inflated(_ bytes: ArraySlice<UInt8>) -> [UInt8]? {
    var length = 0
    let result = Array(bytes).withUnsafeBufferPointer {
        nashi_inflate($0.baseAddress, $0.count, 8_000_000, &length)
    }
    guard let result else { return nil }
    defer { nashi_source_free(result) }
    return Array(UnsafeBufferPointer(start: result, count: length))
}

// The ICC.1 description tag holds ASCII (desc) or localized UTF-16BE (mluc).
// The matrix matcher validates the bounds of every tag before the lookup.
func embeddedProfileName(_ bytes: UnsafeBufferPointer<UInt8>) -> String? {
    let matrix = nashi_icc_matrix(bytes.baseAddress, bytes.count)
    guard matrix != NashiICCMatrixUnknown else { return nil }
    var length = 0
    if let tag = nashi_icc_tag(bytes.baseAddress, "desc", &length), length >= 12 {
        let field = UnsafeBufferPointer(start: tag, count: length)
        let description: String?
        if field.prefix(4).elementsEqual("desc".utf8) {
            let count = Int(nashi_icc_be32(tag + 8))
            description = count > 1 && count <= length - 12 && field[11 + count] == 0
                ? String(bytes: field[12..<(11 + count)], encoding: .ascii) : nil
        } else if field.prefix(4).elementsEqual("mluc".utf8), length >= 28,
                  nashi_icc_be32(tag + 12) == 12 {
            let records = Int(nashi_icc_be32(tag + 8))
            let count = Int(nashi_icc_be32(tag + 20)), offset = Int(nashi_icc_be32(tag + 24))
            description = records > 0 && records <= (length - 16) / 12
                && offset >= 16 + 12 * records && offset <= length
                && count > 0 && count.isMultiple(of: 2) && count <= length - offset
                ? String(bytes: field[offset..<(offset + count)], encoding: .utf16BigEndian) : nil
        } else {
            description = nil
        }
        if let description, !description.isEmpty { return description }
    }
    return matrix == NashiICCMatrixDisplayP3 ? "Display P3" : srgbProfile
}

private func pngEmbeddedProfileName(_ body: [UInt8]) -> String? {
    guard let end = body.firstIndex(of: 0), end > 0, end <= 79,
          body.dropFirst(end + 1).first == 0,
          let profile = inflated(body.dropFirst(end + 2)) else { return nil }
    return profile.withUnsafeBufferPointer(embeddedProfileName)
}

/// The keyword and text of a `tEXt`, `zTXt` or `iTXt` chunk.
private func pngText(_ chunk: PNGChunk) -> (String, String)? {
    guard let end = chunk.body.firstIndex(of: 0) else { return nil }
    let keyword = latin1(chunk.body[..<end])
    var rest = chunk.body[(end + 1)...]
    switch chunk.kind {
    case "tEXt":
        return (keyword, latin1(rest))
    case "zTXt":
        guard rest.first == 0, let text = inflated(rest.dropFirst()) else { return nil }
        return (keyword, latin1(text[...]))
    case "iTXt":
        guard rest.count >= 2 else { return nil }
        let compressed = rest.first == 1
        rest = rest.dropFirst(2)
        // The language tag and the translated keyword.
        for _ in 0..<2 {
            guard let end = rest.firstIndex(of: 0) else { return nil }
            rest = rest[(end + 1)...]
        }
        guard compressed else { return (keyword, String(decoding: rest, as: UTF8.self)) }
        guard let text = inflated(rest) else { return nil }
        return (keyword, String(decoding: text, as: UTF8.self))
    default:
        return nil
    }
}

// U55: a keyword's key in the PNG dictionary and its copy in another dictionary.
private func addText(_ keyword: String, _ text: String, to properties: inout ImageProperties) {
    let key: CFString
    switch keyword {
    case "Title":
        key = kCGImagePropertyPNGTitle
        properties.set("ObjectName", text, in: iptcDictionary)
    case "Description":
        key = kCGImagePropertyPNGDescription
        properties.set("Caption/Abstract", text, in: iptcDictionary)
    case "Copyright":
        key = kCGImagePropertyPNGCopyright
        properties.set("Copyright", text, in: kCGImagePropertyTIFFDictionary)
    case "Comment":
        key = kCGImagePropertyPNGComment
        properties.set("UserComment", text, in: kCGImagePropertyExifDictionary)
    case "Author": key = kCGImagePropertyPNGAuthor
    case "Software": key = kCGImagePropertyPNGSoftware
    case "Disclaimer": key = kCGImagePropertyPNGDisclaimer
    case "Warning": key = kCGImagePropertyPNGWarning
    case "Source": key = "Source"
    default: return
    }
    properties.set(key, text, in: kCGImagePropertyPNGDictionary)
}

private func pngImageProperties(_ data: Data, index: Int, factor: Int) -> PropertyValues {
    let chunks = PNGChunk.all([UInt8](data))
    // U56: without a sound header the dictionary is empty.
    guard let header = chunks.first, header.kind == "IHDR", header.body.count == 13, header.intact else { return [:] }
    var width = bigEndian(header.body[0..<4]), height = bigEndian(header.body[4..<8])
    let depth = Int(header.body[8]), color = Int(header.body[9])
    let depths: [Int: [Int]] = [0: [1, 2, 4, 8, 16], 2: [8, 16], 3: [1, 2, 4, 8], 4: [8, 16], 6: [8, 16]]
    guard width > 0, height > 0, depths[color]?.contains(depth) == true else { return [:] }

    var properties = ImageProperties()
    let png = kCGImagePropertyPNGDictionary
    var found: [String: [UInt8]] = [:]
    var exif: [UInt8]?
    for chunk in chunks.dropFirst() where chunk.intact {
        if let (keyword, text) = pngText(chunk) { addText(keyword, text, to: &properties) }
        else if chunk.kind == "eXIf" { exif = chunk.body }
        else { found[chunk.kind] = chunk.body }
    }
    let gray = color == 0 || color == 4
    let transparent = found["tRNS"] != nil
    let indexed = color == 3 && !transparent
    let animation = PNGAnimation(data)

    // U50: the size is the size of the image that the same factor gives.
    if animation == nil && depth != 16 && !indexed && width / factor > 0 && height / factor > 0 {
        width /= factor
        height /= factor
    }
    properties.set(kCGImagePropertyPixelWidth, width)
    properties.set(kCGImagePropertyPixelHeight, height)
    properties.set(kCGImagePropertyDepth, depth)
    properties.set(kCGImagePropertyColorModel, gray ? kCGImagePropertyColorModelGray : kCGImagePropertyColorModelRGB)
    if color == 4 || color == 6 || transparent || animation != nil {
        properties.set(kCGImagePropertyHasAlpha, true)
    }
    if indexed { properties.set(kCGImagePropertyIsIndexed, true) }
    properties.set(kCGImagePropertyPNGInterlaceType, Int(header.body[12]), in: png)

    let intent = found["sRGB"].flatMap { $0.count == 1 ? Int($0[0]) : nil }
    var gamma = found["gAMA"].flatMap { $0.count == 4 ? bigEndian($0[...]) : nil }
    var chromaticities = found["cHRM"].flatMap { body in
        body.count == 32 ? (0..<8).map { bigEndian(body[4 * $0..<4 * $0 + 4]) } : nil
    }
    // U54: an sRGB chunk states the gamma and the chromaticities too.
    if let intent {
        gamma = srgbGamma
        chromaticities = srgbChromaticities
        properties.set(kCGImagePropertyPNGsRGBIntent, intent, in: png)
    }
    if let gamma { properties.set(kCGImagePropertyPNGGamma, Double(gamma) / 100_000, in: png) }
    if let chromaticities {
        properties.set(kCGImagePropertyPNGChromaticities, chromaticities.map { Double($0) / 100_000 }, in: png)
    }
    // U54: the profile name is stated only for the chunk combinations observed to name it.
    let statesSRGB = intent != nil
        || gamma == srgbGamma && (chromaticities == nil || chromaticities == srgbChromaticities)
    let plainPalette = indexed && gamma == nil && chromaticities == nil
    if !gray && found["iCCP"] == nil && found["cICP"] == nil && (statesSRGB || plainPalette) {
        properties.set(kCGImagePropertyProfileName, srgbProfile)
    }
    let profiles = chunks.prefix { $0.kind != "IDAT" }.filter { $0.kind == "iCCP" }
    if !gray, profiles.count == 1, let profile = profiles.first, profile.intact,
       let name = pngEmbeddedProfileName(profile.body) {
        properties.set(kCGImagePropertyProfileName, name)
    }
    if !gray && found["iCCP"] == nil && found["cICP"] == [12, 13, 0, 1] {
        properties.set(kCGImagePropertyProfileName, "Display P3")
    }

    if let physical = found["pHYs"], physical.count == 9 {
        let x = bigEndian(physical[0..<4]), y = bigEndian(physical[4..<8])
        if physical[8] == 1 {
            properties.set(kCGImagePropertyPNGXPixelsPerMeter, x, in: png)
            properties.set(kCGImagePropertyPNGYPixelsPerMeter, y, in: png)
            if x > 0 && y > 0 {
                properties.set(kCGImagePropertyDPIWidth, (Double(x) * 0.0254).rounded())
                properties.set(kCGImagePropertyDPIHeight, (Double(y) * 0.0254).rounded())
            }
        } else if physical[8] == 0 && x > 0 && y > 0 {
            properties.set(kCGImagePropertyPNGPixelsAspectRatio, Double(y) / Double(x), in: png)
        }
    }

    if let animation {
        let delay = animation.frames[animation.frameIndex(index)].delay
        properties.set(kCGImagePropertyAPNGDelayTime, clampedDelay(delay), in: png)
        properties.set(kCGImagePropertyAPNGUnclampedDelayTime, delay, in: png)
    }
    if let exif { addExif(exif, to: &properties) }
    return properties.values
}

// U20: APNG shows no frame for less than 50 ms.
private func clampedDelay(_ delay: Double) -> Double { max(delay, 0.05) }

// MARK: - JPEG

private func jpegHeader(_ data: Data) -> (header: NashiJPEGHeader, exif: [UInt8]?, iptc: [UInt8]?, profileName: String?)? {
    var header = NashiJPEGHeader()
    let read = data.withUnsafeBytes {
        nashi_jpeg_header($0.bindMemory(to: UInt8.self).baseAddress, $0.count, &header)
    }
    guard read != 0 else { return nil }
    // A failed read leaves no Exif data to free.
    let exif = header.exif.map { Array(UnsafeBufferPointer(start: $0, count: header.exif_size)) }
    let iptc = header.iptc.map { Array(UnsafeBufferPointer(start: $0, count: header.iptc_size)) }
    let profileName = header.icc_data.flatMap {
        embeddedProfileName(UnsafeBufferPointer(start: $0, count: header.icc_size))
    }
    nashi_source_free(header.exif)
    nashi_source_free(header.iptc)
    nashi_source_free(header.icc_data)
    header.icc_data = nil
    header.exif = nil
    header.iptc = nil
    return (header, exif, iptc, profileName)
}

private func jpegImageProperties(_ data: Data, factor: Int) -> PropertyValues {
    guard let (header, exif, iptc, profileName) = jpegHeader(data) else { return [:] }
    var width = Int(header.width), height = Int(header.height)
    if width / factor > 0 && height / factor > 0 {
        width /= factor
        height /= factor
    }
    var properties = ImageProperties()
    properties.set(kCGImagePropertyPixelWidth, width)
    properties.set(kCGImagePropertyPixelHeight, height)
    properties.set(kCGImagePropertyDepth, Int(header.precision))
    properties.set(kCGImagePropertyColorModel,
                   header.gray != 0 ? kCGImagePropertyColorModelGray :
                   header.cmyk != 0 ? kCGImagePropertyColorModelCMYK : kCGImagePropertyColorModelRGB)
    if header.icc == 0 {
        properties.set(kCGImagePropertyProfileName,
                       header.gray != 0 ? "Generic Gray Gamma 2.2 Profile" :
                       header.cmyk != 0 ? "Generic CMYK Profile" : srgbProfile)
    } else if let profileName {
        properties.set(kCGImagePropertyProfileName, profileName)
    }
    if header.jfif != 0 {
        let jfif = kCGImagePropertyJFIFDictionary
        let minor = Int(header.minor)
        properties.set(kCGImagePropertyJFIFVersion, [Int(header.major), minor / 10, minor % 10], in: jfif)
        properties.set(kCGImagePropertyJFIFDensityUnit, Int(header.unit), in: jfif)
        properties.set(kCGImagePropertyJFIFXDensity, Int(header.x_density), in: jfif)
        properties.set(kCGImagePropertyJFIFYDensity, Int(header.y_density), in: jfif)
        if header.progressive != 0 { properties.set(kCGImagePropertyJFIFIsProgressive, true, in: jfif) }
        // U52: dots per inch or per centimeter, in single precision.
        if (header.unit == 1 || header.unit == 2) && header.x_density > 0 && header.y_density > 0 {
            let scale = header.unit == 1 ? 1 : 2.54
            properties.set(kCGImagePropertyDPIWidth, Double(Float(Double(header.x_density) * scale)))
            properties.set(kCGImagePropertyDPIHeight, Double(Float(Double(header.y_density) * scale)))
        }
    }
    if let exif { addExif(exif, to: &properties) }
    if let records = iptc.flatMap({ app13Records($0) }) { addIPTC(records, to: &properties) }
    return properties.values
}

// MARK: - Sources

/// The dictionary of one image of a PNG or JPEG source. `factor` is the subsample factor.
func sourceImageProperties(_ data: Data, type: CFString, index: Int, factor: Int) -> PropertyValues {
    type == "public.png" ? pngImageProperties(data, index: index, factor: factor)
                         : jpegImageProperties(data, factor: factor)
}

/// The dictionary of a PNG or JPEG container.
func sourceContainerProperties(_ data: Data, type: CFString) -> PropertyValues {
    var properties = ImageProperties()
    properties.set(kCGImagePropertyFileSize, data.count)
    // U22: an animated PNG adds its canvas, delays and loop count.
    if type == "public.png", let animation = PNGAnimation(data) {
        let png = kCGImagePropertyPNGDictionary
        properties.set(kCGImagePropertyAPNGCanvasPixelWidth, animation.width, in: png)
        properties.set(kCGImagePropertyAPNGCanvasPixelHeight, animation.height, in: png)
        properties.set(kCGImagePropertyAPNGFrameInfoArray, animation.frames.map {
            [kCGImagePropertyAPNGDelayTime: clampedDelay($0.delay)] as PropertyValues
        }, in: png)
        properties.set(kCGImagePropertyAPNGLoopCount, animation.loopCount, in: png)
    }
    return properties.values
}

/// The orientation that the Exif data of a PNG or JPEG states, or 0.
func sourceExifOrientation(_ data: Data, type: CFString?) -> Int {
    let exif: [UInt8]?
    switch type {
    case "public.png": exif = PNGChunk.all([UInt8](data)).first { $0.kind == "eXIf" }?.body
    case "public.jpeg": exif = jpegHeader(data)?.exif
    default: exif = nil
    }
    return exif.flatMap { TIFFStructure($0)?.orientation } ?? 0
}
