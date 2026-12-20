// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private struct Counted<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, label: String = "initial",
                              journal: Journal = Journal(), advance: Bool = false,
                              resize: CGSize? = nil, fit: CGSize? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root", content: root)
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        r.record(phase + "Counts", journal.counts)
        if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
        else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture(label)
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record(label + "Fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    if advance {
        journal.advance?()
        capture(label + "Changed")
        journal.advance?()
        capture(label + "Again")
    }
    if let resize {
        window.frame.size = resize
        capture(label + "Resized")
    }
}

@MainActor
func probe_SwiftUI_Layout_vstack_spacing_after_nested(_ r: Recorder) {
    observe(r, HStack(spacing: 0) {
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("colorAInner"); Spacer(minLength: 0).measured("colorASpacer") }.measured("colorA")
            Color.red.measured("colorB")
        }.measured("colorPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("rectangleAInner"); Spacer(minLength: 0).measured("rectangleASpacer") }.measured("rectangleA")
            Rectangle().measured("rectangleB")
        }.measured("rectanglePair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("nestedAInner"); Spacer(minLength: 0).measured("nestedASpacer") }.measured("nestedA")
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("nestedBInner"); Spacer(minLength: 0).measured("nestedBSpacer") }.measured("nestedB")
        }.measured("nestedPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("paddedAInner"); Spacer(minLength: 0).measured("paddedASpacer") }.measured("paddedA")
            Color(UIColor.green).measured("paddedBInner").padding(3).measured("paddedB")
        }.measured("paddedPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("framedAInner"); Spacer(minLength: 0).measured("framedASpacer") }.measured("framedA")
            Color(UIColor.blue).frame(width: 13, height: 13).measured("framedB")
        }.measured("framedPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("hiddenAInner"); Spacer(minLength: 0).measured("hiddenASpacer") }.measured("hiddenA")
            Color.red.hidden().measured("hiddenB")
        }.measured("hiddenPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("readerAInner"); Spacer(minLength: 0).measured("readerASpacer") }.measured("readerA")
            Marker(name: "readerB")
        }.measured("readerPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("layeredAInner"); Spacer(minLength: 0).measured("layeredASpacer") }.measured("layeredA")
            ZStack { Color.red.measured("layeredBInner") }.measured("layeredB")
        }.measured("layeredPair").frame(width: 36, height: 180)
        VStack {
            VStack { Color(UIColor.blue).frame(width: 8, height: 11).measured("spacerAInner"); Spacer(minLength: 0).measured("spacerASpacer") }.measured("spacerA")
            Spacer().measured("spacerB")
        }.measured("spacerPair").frame(width: 36, height: 180)
    }.measured("matrix"))
}
