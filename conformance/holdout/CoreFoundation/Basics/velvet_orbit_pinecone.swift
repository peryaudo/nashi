// SPDX-License-Identifier: Apache-2.0
// Identifiers of objects whose classes descend from one another.
import Foundation
import CoreFoundation
import ProbeKit

class LineageProbeParent: NSObject {}
final class LineageProbeChild: LineageProbeParent {}

func probe_CoreFoundation_Basics_velvet_orbit_pinecone(_ r: Recorder) {
    let parent = LineageProbeParent()
    let child = LineageProbeChild()
    r.record("parent_and_child", CFGetTypeID(parent) == CFGetTypeID(child))
    r.record("child_and_text", CFGetTypeID(child) == CFGetTypeID("text" as CFTypeRef))
}
