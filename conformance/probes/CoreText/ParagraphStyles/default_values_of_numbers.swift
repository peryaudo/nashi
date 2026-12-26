// SPDX-License-Identifier: Apache-2.0
import CoreText
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreText_ParagraphStyles_default_values_of_numbers(_ r: Recorder) {
    var storage: [() -> Void] = []
    defer { for release in storage { release() } }
    func setting<T>(_ spec: CTParagraphStyleSpecifier, _ value: T, size: Int? = nil) -> CTParagraphStyleSetting {
        let pointer = UnsafeMutablePointer<T>.allocate(capacity: 1)
        pointer.initialize(to: value)
        storage.append { pointer.deinitialize(count: 1); pointer.deallocate() }
        return CTParagraphStyleSetting(spec: spec, valueSize: size ?? MemoryLayout<T>.size, value: UnsafeRawPointer(pointer))
    }
    func style(_ settings: [CTParagraphStyleSetting]) -> CTParagraphStyle {
        settings.withUnsafeBufferPointer { CTParagraphStyleCreate($0.baseAddress, $0.count) }
    }
    func number(_ spec: CTParagraphStyleSpecifier, _ value: CGFloat) -> CTParagraphStyleSetting { setting(spec, value) }
    func align(_ value: CTTextAlignment) -> CTParagraphStyleSetting { setting(.alignment, value) }
    func wrap(_ value: CTLineBreakMode) -> CTParagraphStyleSetting { setting(.lineBreakMode, value) }
    func direction(_ value: CTWritingDirection) -> CTParagraphStyleSetting { setting(.baseWritingDirection, value) }
    func tab(_ alignment: CTTextAlignment, _ location: Double, _ options: CFDictionary? = nil) -> CTTextTab {
        CTTextTabCreate(alignment, location, options)
    }
    func tabs(_ list: [CTTextTab]) -> CTParagraphStyleSetting { setting(.tabStops, list as CFArray) }
    func readNumber(_ key: String, _ style: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier) {
        var value: CGFloat = -12345
        let filled = CTParagraphStyleGetValueForSpecifier(style, spec, MemoryLayout<CGFloat>.size, &value)
        r.record(key + ".filled", filled)
        r.record(key + ".value", String(describing: Double(value)))
    }
    func readBytes(_ key: String, _ style: CTParagraphStyle, _ spec: CTParagraphStyleSpecifier, _ size: Int) {
        var bytes = [UInt8](repeating: 0xAA, count: 24)
        let filled = bytes.withUnsafeMutableBytes {
            CTParagraphStyleGetValueForSpecifier(style, spec, size, $0.baseAddress!)
        }
        r.record(key + ".filled", filled)
        r.record(key + ".bytes", bytes.map { Int($0) })
    }
    func readTabs(_ style: CTParagraphStyle) -> (Bool, [CTTextTab]?, CFArray?) {
        var reference: Unmanaged<CFArray>?
        let filled = CTParagraphStyleGetValueForSpecifier(style, .tabStops, MemoryLayout<Unmanaged<CFArray>?>.size, &reference)
        let array = reference?.takeUnretainedValue()
        return (filled, array.flatMap { $0 as? [CTTextTab] }, array)
    }
    func describeTabs(_ key: String, _ style: CTParagraphStyle) {
        let (filled, list, _) = readTabs(style)
        r.record(key + ".filled", filled)
        r.record(key + ".present", list != nil)
        guard let list else { return }
        r.record(key + ".count", list.count)
        r.record(key + ".alignments", list.map { Int(CTTextTabGetAlignment($0).rawValue) })
        r.record(key + ".locations", list.map { CTTextTabGetLocation($0) })
        r.record(key + ".hasOptions", list.map { CTTextTabGetOptions($0) != nil })
    }
    let nameable: [CTParagraphStyleSpecifier] = [.alignment, .firstLineHeadIndent, .headIndent, .tailIndent, .tabStops, .defaultTabInterval, .lineBreakMode, .lineHeightMultiple, .maximumLineHeight, .minimumLineHeight, .paragraphSpacing, .paragraphSpacingBefore, .baseWritingDirection, .maximumLineSpacing, .minimumLineSpacing, .lineSpacingAdjustment, .lineBoundsOptions, .count]
    let taken = Set(nameable.map { $0.rawValue })
    guard let unnamedNumber = (0..<CTParagraphStyleSpecifier.count.rawValue).first(where: { !taken.contains($0) }),
          let unnamed = CTParagraphStyleSpecifier(rawValue: unnamedNumber) else { return }
    let empty = CTParagraphStyleCreate(nil, 0)
    let specifiers: [(String, CTParagraphStyleSpecifier)] = [("firstLineHeadIndent", .firstLineHeadIndent), ("headIndent", .headIndent), ("tailIndent", .tailIndent), ("defaultTabInterval", .defaultTabInterval), ("lineHeightMultiple", .lineHeightMultiple), ("maximumLineHeight", .maximumLineHeight), ("minimumLineHeight", .minimumLineHeight), ("unnamed", unnamed), ("paragraphSpacing", .paragraphSpacing), ("paragraphSpacingBefore", .paragraphSpacingBefore), ("maximumLineSpacing", .maximumLineSpacing), ("minimumLineSpacing", .minimumLineSpacing), ("lineSpacingAdjustment", .lineSpacingAdjustment)]
    for (name, spec) in specifiers { readNumber(name, empty, spec) }
}
