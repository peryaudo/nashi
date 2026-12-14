// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLCredential_a_decode_fixture_host(_ r: Recorder) {
    // Exact XML emitted by the simulator in a_capture_xml_host, stored as base64.
    let fixture = """
    PD94bWwgdmVyc2lvbj0iMS4wIiBlbmNvZGluZz0iVVRGLTgiPz4KPCFET0NUWVBFIHBsaXN0IFBVQkxJQyAiLS8vQXBwbGUvL0RU
    RCBQTElTVCAxLjAvL0VOIiAiaHR0cDovL3d3dy5hcHBsZS5jb20vRFREcy9Qcm9wZXJ0eUxpc3QtMS4wLmR0ZCI+CjxwbGlzdCB2
    ZXJzaW9uPSIxLjAiPgo8ZGljdD4KCTxrZXk+JGFyY2hpdmVyPC9rZXk+Cgk8c3RyaW5nPk5TS2V5ZWRBcmNoaXZlcjwvc3RyaW5n
    PgoJPGtleT4kb2JqZWN0czwva2V5PgoJPGFycmF5PgoJCTxzdHJpbmc+JG51bGw8L3N0cmluZz4KCQk8ZGljdD4KCQkJPGtleT4k
    Y2xhc3M8L2tleT4KCQkJPGRpY3Q+CgkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJPGludGVnZXI+MTg8L2ludGVnZXI+CgkJCTwv
    ZGljdD4KCQkJPGtleT5fX25zdXJscHJvdGVjdGlvbnNwYWNlX3Byb3RvX3BsaXN0PC9rZXk+CgkJCTxkaWN0PgoJCQkJPGtleT5D
    RiRVSUQ8L2tleT4KCQkJCTxpbnRlZ2VyPjI8L2ludGVnZXI+CgkJCTwvZGljdD4KCQk8L2RpY3Q+CgkJPGRpY3Q+CgkJCTxrZXk+
    JGNsYXNzPC9rZXk+CgkJCTxkaWN0PgoJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCTxpbnRlZ2VyPjE3PC9pbnRlZ2VyPgoJCQk8
    L2RpY3Q+CgkJCTxrZXk+TlMua2V5czwva2V5PgoJCQk8YXJyYXk+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJ
    CQkJCTxpbnRlZ2VyPjM8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJ
    CTxpbnRlZ2VyPjQ8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxp
    bnRlZ2VyPjU8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRl
    Z2VyPjY8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2Vy
    Pjc8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjg8
    L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjk8L2lu
    dGVnZXI+CgkJCQk8L2RpY3Q+CgkJCTwvYXJyYXk+CgkJCTxrZXk+TlMub2JqZWN0czwva2V5PgoJCQk8YXJyYXk+CgkJCQk8ZGlj
    dD4KCQkJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjEwPC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+
    CgkJCQkJPGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj4xMTwvaW50ZWdlcj4KCQkJCTwvZGljdD4KCQkJCTxkaWN0PgoJ
    CQkJCTxrZXk+Q0YkVUlEPC9rZXk+CgkJCQkJPGludGVnZXI+MTI8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJ
    CQk8a2V5PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjEzPC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQkJPGRpY3Q+CgkJCQkJ
    PGtleT5DRiRVSUQ8L2tleT4KCQkJCQk8aW50ZWdlcj4xNDwvaW50ZWdlcj4KCQkJCTwvZGljdD4KCQkJCTxkaWN0PgoJCQkJCTxr
    ZXk+Q0YkVUlEPC9rZXk+CgkJCQkJPGludGVnZXI+MTU8L2ludGVnZXI+CgkJCQk8L2RpY3Q+CgkJCQk8ZGljdD4KCQkJCQk8a2V5
    PkNGJFVJRDwva2V5PgoJCQkJCTxpbnRlZ2VyPjE2PC9pbnRlZ2VyPgoJCQkJPC9kaWN0PgoJCQk8L2FycmF5PgoJCTwvZGljdD4K
    CQk8c3RyaW5nPnBvcnQ8L3N0cmluZz4KCQk8c3RyaW5nPnNjaGVtZTwvc3RyaW5nPgoJCTxzdHJpbmc+X3ZlcnNpb248L3N0cmlu
    Zz4KCQk8c3RyaW5nPl9raW5kPC9zdHJpbmc+CgkJPHN0cmluZz5ob3N0PC9zdHJpbmc+CgkJPHN0cmluZz5yZWFsbTwvc3RyaW5n
    PgoJCTxzdHJpbmc+dHlwZTwvc3RyaW5nPgoJCTxpbnRlZ2VyPjQ0MzwvaW50ZWdlcj4KCQk8aW50ZWdlcj4xPC9pbnRlZ2VyPgoJ
    CTxpbnRlZ2VyPjM8L2ludGVnZXI+CgkJPHN0cmluZz5wcm90ZWN0aW9uX3NwYWNlPC9zdHJpbmc+CgkJPHN0cmluZz5hcmNoaXZl
    LmV4YW1wbGUuY29tPC9zdHJpbmc+CgkJPHN0cmluZz5tZW1iZXJzPC9zdHJpbmc+CgkJPGludGVnZXI+MjwvaW50ZWdlcj4KCQk8
    ZGljdD4KCQkJPGtleT4kY2xhc3Nlczwva2V5PgoJCQk8YXJyYXk+CgkJCQk8c3RyaW5nPk5TTXV0YWJsZURpY3Rpb25hcnk8L3N0
    cmluZz4KCQkJCTxzdHJpbmc+TlNEaWN0aW9uYXJ5PC9zdHJpbmc+CgkJCQk8c3RyaW5nPk5TT2JqZWN0PC9zdHJpbmc+CgkJCTwv
    YXJyYXk+CgkJCTxrZXk+JGNsYXNzbmFtZTwva2V5PgoJCQk8c3RyaW5nPk5TTXV0YWJsZURpY3Rpb25hcnk8L3N0cmluZz4KCQk8
    L2RpY3Q+CgkJPGRpY3Q+CgkJCTxrZXk+JGNsYXNzZXM8L2tleT4KCQkJPGFycmF5PgoJCQkJPHN0cmluZz5OU1VSTFByb3RlY3Rp
    b25TcGFjZTwvc3RyaW5nPgoJCQkJPHN0cmluZz5OU09iamVjdDwvc3RyaW5nPgoJCQk8L2FycmF5PgoJCQk8a2V5PiRjbGFzc25h
    bWU8L2tleT4KCQkJPHN0cmluZz5OU1VSTFByb3RlY3Rpb25TcGFjZTwvc3RyaW5nPgoJCTwvZGljdD4KCTwvYXJyYXk+Cgk8a2V5
    PiR0b3A8L2tleT4KCTxkaWN0PgoJCTxrZXk+cm9vdDwva2V5PgoJCTxkaWN0PgoJCQk8a2V5PkNGJFVJRDwva2V5PgoJCQk8aW50
    ZWdlcj4xPC9pbnRlZ2VyPgoJCTwvZGljdD4KCTwvZGljdD4KCTxrZXk+JHZlcnNpb248L2tleT4KCTxpbnRlZ2VyPjEwMDAwMDwv
    aW50ZWdlcj4KPC9kaWN0Pgo8L3BsaXN0Pgo=
    """
    guard let data = Data(base64Encoded: fixture, options: .ignoreUnknownCharacters) else {
        r.record("decoded", false)
        return
    }
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClass: URLProtectionSpace.self, from: data)
    r.record("decoded", decoded != nil)
    guard let value = decoded else { return }
    let space = value
    r.record("host", space.host)
    r.record("port", space.port)
    r.record("protocol", space.protocol)
    r.record("proxyType", space.proxyType)
    r.record("realm", space.realm)
    r.record("authenticationMethod", space.authenticationMethod)
    r.record("isProxy", space.isProxy())
    r.record("receivesCredentialSecurely", space.receivesCredentialSecurely)
    r.record("distinguishedNameLengths", space.distinguishedNames?.map { $0.count })
}
