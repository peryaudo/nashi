// SPDX-License-Identifier: Apache-2.0
// The ObjectiveC module's Bool bridge, isolated so the metadata test needs no framework build.
@frozen
public struct ObjCBool {
    @usableFromInline var value: Int8
}

public func _convertBoolToObjCBool(_ value: Bool) -> ObjCBool {
    ObjCBool(value: value ? 1 : 0)
}

public func _convertObjCBoolToBool(_ value: ObjCBool) -> Bool {
    value.value != 0
}
