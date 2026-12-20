// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

@MainActor
func probe_SwiftUI_Layout_alignment_values(_ r: Recorder) {
    let columns: [HorizontalAlignment] = [.leading, .center, .trailing]
    let rows: [VerticalAlignment] = [.top, .center, .bottom]
    let values: [Alignment] = [Alignment.topLeading, .top, .topTrailing, .leading, .center, .trailing, .bottomLeading, .bottom, .bottomTrailing]
    r.record("constructed", values.enumerated().map { index, value in value == Alignment(horizontal: columns[index % 3], vertical: rows[index / 3]) })
    r.record("horizontal", values.map { value in columns.map { $0 == value.horizontal } })
    r.record("vertical", values.map { value in rows.map { $0 == value.vertical } })
}
