// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether the text of an assign subscriber changes with the completion.
import Combine
import Foundation
import ProbeKit

func probe_Combine_Sink_assign_description_after_completion(_ r: Recorder) {
    let encoder = JSONEncoder()
    let assign = Subscribers.Assign<JSONEncoder, JSONEncoder.OutputFormatting>(object: encoder, keyPath: \JSONEncoder.outputFormatting)
    let before = assign.description
    assign.receive(completion: .finished)
    r.record("unchanged", assign.description == before)
    r.record("description", assign.description)
}
