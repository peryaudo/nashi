// SPDX-License-Identifier: Apache-2.0
// Identifiers within a Swift class hierarchy without NSObject.
import Foundation
import CoreFoundation
import ProbeKit

class RootlessProbeParent {}
final class RootlessProbeChild: RootlessProbeParent {}
final class RootlessProbeObject: NSObject {}

func probe_CoreFoundation_Basics_saffron_glacier_tambourine(_ r: Recorder) {
    let parent = RootlessProbeParent()
    let child = RootlessProbeChild()
    r.record("parent_and_child", CFGetTypeID(parent) == CFGetTypeID(child))
    r.record("child_and_object_subclass", CFGetTypeID(child) == CFGetTypeID(RootlessProbeObject()))
}
