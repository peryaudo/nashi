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

// Never called: the view is not instantiated. SwiftUI's Transaction has no public initializer on every platform.
private func suppliedTransaction() -> Transaction {
    preconditionFailure()
}

@MainActor
private struct Forms: View {
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: [SortDescriptor(\Row.rank)], transaction: nil) private var described: [Row]
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: \Row.rank, order: .reverse, transaction: nil) private var keyed: [Row]
    @Query(filter: #Predicate<Row> { $0.rank > 0 }, sort: \Row.score, order: .forward, transaction: nil) private var optionalKeyed: [Row]
    @Query(FetchDescriptor<Row>(sortBy: [SortDescriptor(\Row.name)]), transaction: nil) private var fetched: [Row]
    @Query(transaction: suppliedTransaction()) private var bare: [Row]

    var body: some View { EmptyView() }
}

@MainActor
func probe_SwiftData_ContainersAndQueries_compile_macro_Query_transaction(_ r: Recorder) {
    _ = Forms.self
    r.record("compiles", true)
}
