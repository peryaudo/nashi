// SPDX-License-Identifier: Apache-2.0
// The view effects, pictured and tapped in a session (docs/spec/SwiftUI/ViewEffects.md).
import Glibc
import SwiftUI

private func log(_ line: String) {
    print("effect \(line)")
    fflush(nil)
}

private let green = Color(red: 0, green: 1, blue: 0)
private let red = Color(red: 1, green: 0, blue: 0)
private let blue = Color(red: 0, green: 0, blue: 1)

private func box(_ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height)
}

private extension View {
    func at(_ x: CGFloat, _ y: CGFloat) -> some View { padding(.leading, x).padding(.top, y) }
}

private struct Drawn: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            box(green, 80, 80).frame(width: 40, height: 40).clipped().at(20, 100)
            box(green, 40, 40).clipShape(RoundedRectangle(cornerRadius: 20)).at(100, 100)
            box(green, 40, 40).shadow(color: red, radius: 0, x: 20, y: 20).at(180, 100)
            Text("HHHH").font(.system(size: 30)).shadow(color: red, radius: 0, x: 0, y: 60).at(260, 100)
            box(green, 20, 20).scaleEffect(2).at(30, 210)
            box(green, 80, 20).rotationEffect(.degrees(90)).at(90, 230)
            box(Color(red: 0.4, green: 0.2, blue: 0.6), 40, 40).brightness(0.2).at(180, 200)
            box(red, 40, 40).saturation(0).at(240, 200)
            box(green, 40, 20).position(x: 50, y: 30).frame(width: 100, height: 60).at(20, 300)
            ZStack {
                box(green, 60, 60).zIndex(1)
                box(blue, 40, 40)
            }.at(140, 300)
            Text("HH").font(.system(size: 20)).scaleEffect(3).at(260, 300)
        }
    }
}

private struct Touched: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            ZStack {
                box(green, 100, 60).onTapGesture { log("behind") }
                box(blue, 40, 40).onTapGesture { log("disallowed front") }.allowsHitTesting(false)
            }.at(20, 420)
            box(red, 40, 40).onTapGesture { log("scaled within") }.scaleEffect(2).at(180, 420)
            box(red, 40, 40).scaleEffect(2).onTapGesture { log("scaled without") }.at(290, 420)
            ZStack {
                box(blue, 80, 60).onTapGesture { log("raised") }.zIndex(1)
                box(red, 80, 60).onTapGesture { log("lowered") }
            }.at(20, 520)
            box(red, 80, 60).allowsHitTesting(false).onTapGesture { log("nothing to hit") }.at(180, 520)
            box(red, 80, 60).onTapGesture { log("last") }.at(290, 520)
            ZStack {
                box(red, 40, 40).position(x: 30, y: 30).onTapGesture { log("placed back") }
                box(red, 40, 40).position(x: 150, y: 30).onTapGesture { log("placed front") }
            }.frame(width: 200, height: 60).at(20, 590)
            box(red, 40, 40).allowsHitTesting(false).padding(5).frame(width: 60, height: 60)
                .onTapGesture { log("nothing around it") }.at(230, 590)
            box(red, 40, 40).allowsHitTesting(false).padding(5).contentShape(Rectangle())
                .onTapGesture { log("shaped") }.at(20, 360)
            box(red, 40, 30).position(x: 20, y: 15).frame(width: 80, height: 60).padding(5)
                .onTapGesture { log("placed in a frame") }.at(300, 585)
            // A control under an effect in a row stays in its row.
            List {
                Toggle(isOn: .constant(true)) { Text("On") }.brightness(0)
            }.frame(height: 100).at(0, 660)
            // So does one under an effect around the whole list.
            List {
                Toggle(isOn: .constant(true)) { Text("On") }
            }.frame(height: 100).allowsHitTesting(false).at(0, 770)
        }
    }
}

@main private struct ViewEffectsApp: App {
    var body: some Scene {
        WindowGroup {
            ZStack(alignment: .topLeading) {
                Drawn()
                Touched()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Color.white)
            .ignoresSafeArea()
        }
    }
}
