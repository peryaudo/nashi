// SPDX-License-Identifier: Apache-2.0
import SwiftUI

struct ThumbRows: View {
    @Binding var level: Double
    @State private var on = false

    var body: some View {
        Slider(value: $level).frame(width: 240).tint(.purple)
        Slider(value: .constant(0)).frame(width: 240).disabled(true)
        Slider(value: .constant(1)).frame(width: 240)
        Toggle("On", isOn: .constant(true)).frame(width: 240).tint(.purple).disabled(true)
        Toggle("Off", isOn: $on).frame(width: 240)
    }
}

struct ThumbScreen: View {
    @State private var level = 0.5
    @State private var screen = 0
    @State private var dark = false
    @State private var sheet = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Button("Stack") { screen = 0 }.frame(width: 70)
                Button("List") { screen = 1 }.frame(width: 70)
                Button("Form") { screen = 2 }.frame(width: 70)
                Button("Sheet") { sheet = true }.frame(width: 70)
                Button("Mode") { dark.toggle() }.frame(width: 70)
            }
            .frame(height: 44)
            if screen == 0 {
                VStack(spacing: 16) { ThumbRows(level: $level) }
                    .padding(.top, 77.5)
                Spacer()
            } else if screen == 1 {
                List { ThumbRows(level: $level) }.listStyle(.plain)
            } else {
                Form { ThumbRows(level: $level) }
            }
        }
        .padding(.top, 63)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(dark ? Color.black : Color.white)
        .ignoresSafeArea()
        .sheet(isPresented: $sheet) {
            List { ThumbRows(level: $level) }.listStyle(.plain)
                .environment(\.colorScheme, dark ? .dark : .light)
        }
        .environment(\.colorScheme, dark ? .dark : .light)
    }
}

struct SliderThumbApp: App {
    var body: some Scene { WindowGroup { ThumbScreen() } }
}

SliderThumbApp.main()
