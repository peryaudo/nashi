// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftData
import SwiftUI
import ProbeKit

@Model
private final class Row {
    var name: String = ""
    var rank: Int = 0
    var score: Int?
    init() {}
}

@MainActor
private struct Forms: View {
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: [SortDescriptor(\Row.rank)], animation: .default) private var described: [Row]
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: \Row.rank, order: .reverse, animation: .default) private var keyed: [Row]
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: \Row.score, order: .forward, animation: .default) private var optionalKeyed: [Row]
    @Query(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.name)]), animation: .default) private var fetched: [Row]
    @Query(animation: .linear) private var bare: [Row]

    var body: some View { EmptyView() }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_compile_macro_Query_animation(_ r: Recorder) {
    _ = Forms.self
    r.record("compiles", true)
}
