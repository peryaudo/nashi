// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import ProbeKit

private struct InventoryTypedRow: Identifiable { let id: Int }

@MainActor
func probe_SwiftUI_FirstAppInventory_compile_initializer_result_types(_ r: Recorder) {
    let reference = {
        let list: List<Never, Text> = List { Text("Row") }
        let group: Group<Text> = Group { Text("Group") }
        let each: ForEach<[InventoryTypedRow], Int, Text> = ForEach([InventoryTypedRow(id: 1)]) { _ in Text("Row") }
        let explicit: ForEach<[Int], Int, Text> = ForEach([1], id: \.self) { _ in Text("Row") }
        let section: Section<Text, Text, EmptyView> = Section(header: Text("Header")) { Text("Row") }
        let picker: Picker<Text, Int, Text> = Picker("Title", selection: Binding.constant(1)) { Text("Choice") }
        let slider: Slider<EmptyView, EmptyView> = Slider(value: Binding.constant(0.5), in: 0...1)
        let progress: ProgressView<EmptyView, EmptyView> = ProgressView()
        _ = (list, group, each, explicit, section, picker, slider, progress)
    }
    _ = reference
    r.record("compiles", true)
}
