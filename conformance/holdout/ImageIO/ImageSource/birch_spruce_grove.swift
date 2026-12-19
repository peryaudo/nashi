// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 56 x 40.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_birch_spruce_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAEBAQEBAQEBAQEBAQECAgMCAgICAgQDAwIDBQQFBQUEBAQFBgcGBQUHBgQEBgkGBwgICAgIBQYJCgkICgcICAj/2wBDAQEBAQICAgQCAgQIBQQFCAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAgICAj/wAARCAAoADgDAREAAhEBAxEB/8QAHwAAAQUBAQEBAQEAAAAAAAAAAAECAwQFBgcICQoL/8QAtRAAAgEDAwIEAwUFBAQAAAF9AQIDAAQRBRIhMUEGE1FhByJxFDKBkaEII0KxwRVS0fAkM2JyggkKFhcYGRolJicoKSo0NTY3ODk6Q0RFRkdISUpTVFVWV1hZWmNkZWZnaGlqc3R1dnd4eXqDhIWGh4iJipKTlJWWl5iZmqKjpKWmp6ipqrKztLW2t7i5usLDxMXGx8jJytLT1NXW19jZ2uHi4+Tl5ufo6erx8vP09fb3+Pn6/8QAHwEAAwEBAQEBAQEBAQAAAAAAAAECAwQFBgcICQoL/8QAtREAAgECBAQDBAcFBAQAAQJ3AAECAxEEBSExBhJBUQdhcRMiMoEIFEKRobHBCSMzUvAVYnLRChYkNOEl8RcYGRomJygpKjU2Nzg5OkNERUZHSElKU1RVVldYWVpjZGVmZ2hpanN0dXZ3eHl6goOEhYaHiImKkpOUlZaXmJmaoqOkpaanqKmqsrO0tba3uLm6wsPExcbHyMnK0tPU1dbX2Nna4uPk5ebn6Onq8vP09fb3+Pn6/9oADAMBAAIRAxEAPwD816/Hz/qoCgAoA+lP2ef+Zv8A+3T/ANq183xD9j5/of8ANf8A6Qz/AM0h/wB1D/3SPpSvmz/mvCgAoA/Nev0g/wDSgCgAoA+lP2ef+Zv/AO3T/wBq183xD9j5/of81/8ApDP/ADSH/dQ/90j6Ur5s/wCa8KACgD8q/wDhKP8Apx/8i/8A1q/20/4pa/8AU9/8tf8A74P+rD/iuF/1TH/l7/8Aegf8JR/04/8AkX/61H/FLX/qe/8Alr/98B/xXC/6pj/y9/8AvQP+Eo/6cf8AyL/9aj/ilr/1Pf8Ay1/++A/4rhf9Ux/5e/8A3ofoJ+wn4B/4W5/wtP8A4m3/AAj/APZ/9m/8sPP87zPtP+0m3Hle+c9sV/ln+0t4B/4gL/Yv73+0f7R+s/Z9h7P2HsP71bn5/bf3eXl630/nfx74k/4m7+qe5/Yv9i+06/W/bfW+Tyw3s/Z/Vv7/AD8/2eX3v0E/4Zc/6nn/AMpn/wBtr/LP/ic//qW/+Vv/ALkfzv8A8Uhv+qh/8tP/AL5D/hlz/qef/KZ/9to/4nP/AOpb/wCVv/uQf8Uhv+qh/wDLT/75D/hlz/qef/KZ/wDbaP8Aic//AKlv/lb/AO5B/wAUhv8Aqof/AC0/++T+cuv/AEBD+HwoAKAP10/4JXf812/7gv8A7e1/zF/6Rz/zRv8A3Uf/AHRP9QP2bv8AzOf+5b/3OfrpX/MWf6gBQAUAfyL1/wCnQf8AL+FABQB+un/BK7/mu3/cF/8Ab2v+Yv8A0jn/AJo3/uo/+6J/qB+zd/5nP/ct/wC5z9dK/wCYs/1ACgAoA//Z")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
