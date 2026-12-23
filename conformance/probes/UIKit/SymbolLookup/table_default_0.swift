// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_default_0(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "xmark", "checkmark", "trash", "plus",
        "square.and.arrow.up", "chevron.right", "ellipsis", "info.circle",
        "chevron.forward", "pencil", "arrow.clockwise", "safari",
        "chevron.down", "circle", "checkmark.circle", "doc.on.doc",
        "magnifyingglass", "lock", "calendar", "camera",
        "chevron.left", "exclamationmark.triangle", "link", "star",
        "arrow.2.squarepath", "at", "person.crop.circle", "sparkles",
        "arrow.up", "chevron.backward", "eye", "folder",
        "list.bullet", "photo.on.rectangle.angled", "arrow.up.arrow.down", "clock",
        "gear", "gearshape", "line.3.horizontal.decrease.circle", "photo",
        "questionmark.circle", "waveform", "bookmark", "chevron.up.chevron.down",
        "doc", "eye.slash", "globe", "bell",
        "person.badge.plus", "quote.opening", "server.rack", "tray",
        "xmark.circle", "arrow.down.circle", "arrow.uturn.down", "arrowshape.up.circle",
        "bird", "chart.bar", "doc.text", "gearshape.arrow.triangle.2.circlepath",
        "message", "number", "speaker.slash", "square.grid.2x2",
        "arrow.down", "arrow.forward", "arrow.up.right", "arrowshape.turn.up.left",
        "box.truck", "clock.arrow.circlepath", "ellipsis.circle", "exclamationmark.circle",
        "fork.knife", "iphone", "minus.circle", "network.badge.shield.half.filled",
        "paintpalette", "person.badge.minus", "plus.circle", "questionmark",
        "quote.bubble", "repeat", "xmark.icloud.fill", "antenna.radiowaves.left.and.right",
        "applewatch.radiowaves.left.and.right", "doc.on.clipboard", "doc.richtext", "exclamationmark.bubble",
        "gobackward.10", "goforward.10", "heart", "livephoto",
        "lock.open", "moon", "network", "paperplane",
        "photo.on.rectangle", "pin", "rectangle.portrait.and.arrow.right", "square",
        "square.and.pencil", "wifi.exclamationmark", "archivebox", "arrow.left",
        "arrow.right", "arrow.triangle.2.circlepath", "bell.slash", "books.vertical",
        "bubble.left.and.bubble.right", "bubble.left.and.text.bubble.right", "building.2", "building.columns",
        "captions.bubble", "chevron.up", "document.on.document", "dot.radiowaves.right",
        "folder.badge.plus", "forward.end", "largecircle.fill.circle", "lock.rotation",
        "pencil.and.scribble", "person", "person.2", "person.3",
        "person.crop.circle.badge.xmark", "photo.badge.exclamationmark", "questionmark.square.dashed", "repeat.1",
        "shippingbox", "square.and.arrow.down", "square.stack", "tag",
        "text.bubble", "wallet.pass", "wifi.slash", "arrow.backward",
        "arrow.counterclockwise", "arrow.down.to.line", "arrow.left.arrow.right", "arrow.left.arrow.right.circle",
        "arrow.up.circle", "badge.plus.radiowaves.right", "bell.badge", "book.closed",
        "character.bubble", "checkmark.seal", "checkmark.shield", "chevron.down.circle",
        "doc.text.magnifyingglass", "envelope", "face.smiling", "faceid",
        "highlighter", "house", "icloud.and.arrow.down", "icloud.slash",
        "laptopcomputer.and.arrow.down", "line.3.horizontal", "line.3.horizontal.decrease", "list.bullet.below.rectangle",
        "livephoto.slash", "lock.shield", "mic", "network.slash",
        "pencil.line", "person.badge.key", "person.crop.circle.badge.exclamationmark", "photo.badge.plus",
        "pip.enter", "play.circle", "record.circle", "rectangle.grid.2x2",
        "sidebar.left", "slider.horizontal.3", "speaker", "sun.max",
        "testtube.2", "textformat.abc", "tray.full", "trophy",
        "video", "video.slash", "wand.and.stars", "wifi",
        "wifi.exclamationmark.circle", "xmark.icloud", "1.circle", "2.circle",
        "3.circle", "5.arrow.trianglehead.clockwise", "5.arrow.trianglehead.counterclockwise", "antenna.radiowaves.left.and.right.slash",
        "applewatch", "applewatch.slash", "arrow.down.circle.dotted", "arrow.down.doc",
        "arrow.down.right", "arrow.down.right.and.arrow.up.left", "arrow.trianglehead.clockwise", "arrow.turn.down.right",
        "arrow.turn.up.left", "arrow.up.forward", "arrow.up.left.and.arrow.down.right", "arrow.up.right.circle",
        "arrow.up.right.square", "arrow.uturn.backward", "arrow.uturn.backward.circle", "arrow.uturn.down.circle",
        "arrow.uturn.forward", "arrow.uturn.right", "backward.end", "bell.and.waves.left.and.right",
        "book.pages", "bookmark.slash", "bubble.right", "calendar.badge.clock",
        "calendar.badge.plus", "camera.macro.circle", "character.book.closed", "chart.bar.yaxis",
        "chart.line.uptrend.xyaxis", "checklist.checked", "checklist.unchecked", "checkmark.icloud",
        "checkmark.rectangle", "chevron.backward.circle", "chevron.compact.up", "chevron.left.2",
        "chevron.right.2", "chevron.up.circle", "circle.lefthalf.filled", "circle.righthalf.filled",
        "circle.slash", "clock.arrow.trianglehead.counterclockwise.rotate.90", "cloud", "cloud.sun",
        "cube", "cylinder.split.1x2", "delete.left", "doc.badge.gearshape",
        "doc.badge.plus", "doc.plaintext", "doc.text.viewfinder", "doc.zipper",
        "ellipsis.curlybraces", "envelope.badge", "envelope.circle", "envelope.open",
        "exclamationmark.octagon", "externaldrive", "faxmachine", "figure.2.circle",
        "flag", "flask", "folder.badge.minus", "folder.badge.person.crop",
        "gauge.with.dots.needle.33percent", "gearshape.2", "globe.europe.africa", "gobackward",
        "hand.draw", "hand.raised", "hand.raised.slash", "hand.tap",
        "hand.thumbsdown", "hand.thumbsup", "hand.wave", "hifispeaker",
        "icloud", "icloud.and.arrow.up", "infinity", "internaldrive",
        "key.horizontal", "key.icloud", "keyboard", "laptopcomputer.and.iphone",
        "leaf", "list.bullet.rectangle", "list.bullet.rectangle.portrait", "mail",
        "mappin.and.ellipse", "minus", "note.text", "party.popper",
        "pencil.and.list.clipboard", "pencil.slash", "person.2.circle", "person.3.sequence",
        "person.crop.circle.badge.plus", "phone", "pin.slash", "play.rectangle",
        "plus.bubble", "poweroutlet.type.b", "qrcode.viewfinder", "questionmark.folder",
        "rectangle.compress.vertical", "rectangle.expand.vertical", "rectangle.portrait.and.arrow.forward", "rectangle.split.2x1",
        "rectangle.stack", "rectangle.stack.badge.minus", "shield", "shield.checkerboard",
        "shuffle", "sidebar.right", "slowmo", "smiley",
        "sparkle.magnifyingglass", "speaker.wave.2", "speaker.wave.3", "square.on.square",
        "square.on.square.dashed", "storefront", "suitcase", "sun.min"]
    for name in names {
        r.record(name, row(UIImage(systemName: name)))
    }
}
