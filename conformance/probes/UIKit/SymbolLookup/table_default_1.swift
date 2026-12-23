// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SymbolLookup_table_default_1(_ r: Recorder) {
    func num(_ x: CGFloat) -> Any { x.isFinite ? (Double(x) as Any) : (String(describing: x) as Any) }
    func row(_ image: UIImage?) -> [Any] {
        guard let i = image else { return [] }
        let a = i.alignmentRectInsets
        var values: [Any] = [num(i.size.width), num(i.size.height), num(a.top), num(a.left), num(a.bottom), num(a.right)]
        if let b = i.baselineOffsetFromBottom { values.append(num(b)) }
        return values
    }
    let names: [String] = [
        "sunrise", "sunset", "tablecells", "text.alignleft",
        "text.badge.checkmark", "text.badge.minus", "text.document", "text.page",
        "textformat", "textformat.size", "timer", "tray.and.arrow.up",
        "wand.and.sparkles", "waveform.path", "xmark.bin", "zzz",
        "key", "scope", "book", "play",
        "questionmark.app", "scroll", "arrow.2.circlepath", "gift",
        "pause", "globe.americas", "chart.bar.xaxis", "crown",
        "translate", "arrow.up.to.line", "arrowtriangle.down.circle", "bold",
        "bolt", "checkmark.square", "clock.arrow.2.circlepath", "doc.badge.arrow.up",
        "film", "minus.square", "plusminus", "qrcode",
        "rectangle", "signature", "arrow.up.arrow.down.circle", "arrowshape.down.circle",
        "bubble.left", "c.circle", "crop", "flame",
        "hammer", "list.dash.header.rectangle", "newspaper", "person.text.rectangle",
        "photo.stack", "play.tv", "rectangle.grid.3x2", "rectangle.on.rectangle",
        "square.grid.3x3", "square.stack.3d.up", "star.circle", "ant",
        "apps.iphone", "arrow.2.circlepath.circle", "arrow.clockwise.icloud", "arrow.down.and.line.horizontal.and.arrow.up",
        "arrow.triangle.2.circlepath.icloud", "arrow.turn.down.left", "arrow.up.and.down.text.horizontal", "arrow.up.and.line.horizontal.and.arrow.down",
        "arrow.up.bin", "arrow.up.document", "arrow.up.forward.square", "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left",
        "arrowshape.down", "arrowshape.turn.up.left.circle", "birthday.cake", "briefcase",
        "bubbles.and.sparkles", "building.2.crop.circle", "camera.circle", "camera.macro",
        "checkmark.diamond", "chevron.down.2", "chevron.left.forwardslash.chevron.right", "circle.hexagongrid",
        "clock.badge", "cloud.bolt", "code.on.square", "diamond",
        "doc.viewfinder", "document.badge.gearshape", "ellipsis.bubble", "figure.climbing",
        "figure.wave", "filemenu.and.selection", "folder.badge.gearshape", "gauge.with.dots.needle.bottom.100percent",
        "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "goforward", "hare", "inset.filled.circle",
        "italic", "lightbulb", "line.horizontal.3.decrease.circle", "link.badge.plus",
        "list.bullet.indent", "list.clipboard", "mail.stack", "multiply",
        "multiply.circle", "music.note", "paperclip", "person.2.slash",
        "person.2.wave.2", "person.crop.circle.badge.checkmark", "person.crop.rectangle.stack", "person.slash",
        "plus.square", "point.3.filled.connected.trianglepath.dotted", "rectangle.and.pencil.and.ellipsis", "rectangle.and.text.magnifyingglass",
        "rectangle.grid.1x2", "rectangle.leftthird.inset.filled", "scanner", "shield.checkered",
        "shield.lefthalf.filled", "shield.slash", "slash.circle", "stop.circle",
        "strikethrough", "switch.2", "terminal", "text.append",
        "text.below.photo", "text.book.closed", "text.cursor", "text.magnifyingglass",
        "text.pad.header", "text.viewfinder", "textformat.subscript", "textformat.superscript",
        "trash.circle", "trash.slash", "xmark.shield", "xmark.square",
        "checkmark.circle.fill", "exclamationmark.triangle.fill", "play.fill", "star.fill",
        "xmark.circle.fill", "plus.circle.fill", "minus.circle.fill", "pause.fill",
        "lock.fill", "checkmark.seal.fill", "heart.fill", "trash.fill",
        "bell.fill", "circle.fill", "bookmark.fill", "checkmark.square.fill",
        "folder.fill", "person.badge.key.fill", "person.fill.badge.plus", "bird.fill",
        "forward.end.fill", "mic.fill", "paperplane.fill", "arrowshape.turn.up.left.fill",
        "cup.and.saucer.fill", "icloud.and.arrow.down.fill", "icloud.fill", "photo.fill",
        "repeat.1.circle.fill", "square.grid.2x2.fill", "sun.max.fill", "app.badge.fill",
        "bell.badge.fill", "books.vertical.fill", "camera.fill", "chart.bar.fill",
        "delete.left.fill", "drop.fill", "exclamationmark.circle.fill", "externaldrive.fill.badge.icloud",
        "flame.fill", "info.circle.fill", "ladybug.fill", "mountain.2.fill",
        "pause.circle.fill", "person.2.fill", "person.fill", "photo.on.rectangle.angled.fill",
        "pin.fill", "play.circle.fill", "poweroutlet.type.b.fill", "video.fill",
        "xmark.octagon.fill", "1.circle.fill", "2.circle.fill", "3.circle.fill",
        "arrow.up.circle.fill", "arrowshape.turn.up.left.circle.fill", "arrowtriangle.down.fill", "arrowtriangle.up.fill",
        "backward.end.fill", "battery.100", "bolt.fill", "bolt.trianglebadge.exclamationmark.fill",
        "bubble.right.fill", "checkmark.rectangle.fill", "chevron.up.circle.fill", "circlebadge.fill",
        "clear.fill", "clock.fill", "doc.text.fill", "dollarsign.circle.fill",
        "ellipsis.circle.fill", "exclamationmark.bubble.fill", "exclamationmark.shield.fill", "flag.fill",
        "flask.fill", "forward.fill", "gearshape.fill", "globe.americas.fill",
        "hand.tap.fill", "hand.wave.fill", "hands.sparkles.fill", "hourglass.bottomhalf.fill",
        "hourglass.tophalf.fill", "icloud.and.arrow.up.fill", "key.fill", "keyboard.fill",
        "lightbulb.max.fill", "lock.slash.fill", "minus.square.fill", "moon.fill",
        "multiply.circle.fill", "paintpalette.fill", "person.3.fill", "person.circle.fill",
        "person.crop.circle.badge.xmark.fill", "person.crop.circle.fill", "person.fill.and.arrow.left.and.arrow.right", "person.fill.checkmark",
        "person.fill.viewfinder", "photo.badge.exclamationmark.fill", "photo.stack.fill", "play.rectangle.fill",
        "plus.message.fill", "plus.square.fill", "questionmark.circle.fill", "quote.bubble.fill",
        "rectangle.grid.2x2.fill", "rectangle.stack.badge.person.crop.fill", "rectangle.stack.fill", "speaker.slash.fill",
        "speaker.wave.2.fill", "square.and.arrow.down.fill", "square.and.arrow.up.fill", "square.stack.3d.up.fill",
        "square.stack.fill", "stop.fill", "sun.min.fill", "tray.fill",
        "triangle.fill", "wrench.adjustable.fill", "wrench.and.screwdriver.fill", "xmark.bin.fill",
        "battery.100percent", "cellularbars", "house.fill", "internaldrive.fill",
        "circle.grid.2x2.fill", "doc.on.doc.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "archivebox.fill",
        "arrow.down.circle.fill", "arrow.triangle.2.circlepath.icloud.fill", "banknote.fill", "bubble.left.fill",
        "chart.pie.fill", "checkmark.icloud.fill", "doc.plaintext.fill", "envelope.circle.fill",
        "exclamationmark.icloud.fill", "externaldrive.fill", "face.smiling.inverse", "gearshape.2.fill",
        "graduationcap.fill", "hand.draw.fill", "hand.point.up.braille.fill", "hand.point.up.left.fill",
        "hand.raised.fill", "hare.fill", "icloud.slash.fill", "inset.filled.leadinghalf.rectangle",
        "line.3.horizontal.decrease.circle.fill", "line.horizontal.3.decrease.circle.fill", "link.circle.fill", "list.bullet.rectangle.fill",
        "list.clipboard.fill", "lock.circle.fill", "moon.zzz.fill", "person.crop.rectangle.stack.fill",
        "photo.badge.plus.fill", "plusminus.circle.fill", "repeat.circle.fill", "square.and.arrow.up.circle.fill",
        "square.and.line.vertical.and.square.fill", "square.grid.3x3.fill", "square.text.square.fill", "text.bubble.fill",
        "text.page.fill", "tree.fill", "wallet.fill"]
    for name in names {
        r.record(name, row(UIImage(systemName: name)))
    }
}
