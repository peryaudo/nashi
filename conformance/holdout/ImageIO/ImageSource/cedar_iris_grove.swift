// SPDX-License-Identifier: Apache-2.0
// Pillow on Linux, flat quadrants RGB (210,35,70), (40,180,90), (25,80,220), (230,170,35). Dimensions 54 x 36.
import Foundation
import CoreGraphics
import ImageIO
import ProbeKit

func probe_ImageIO_ImageSource_cedar_iris_grove(_ r: Recorder) {
    let data = Data(base64Encoded: "R0lGODdhNgAkAIEAAOaqIyi0WhlQ3NIjRiwAAAAANgAkAEAIyAAHCBxIsKBBgwESKlzIsGHDgxAjDnRIsaJCiRgRWtzIUIDHjyBDihQJoKTJkyhTphzJsuVHlTBjmsxIUyDHmwlr0sR506VPkjKDovxJ1KPQoyV1ZuTJUSlGphudSoRqUWpEqhWLEkV6VOtPrkK9+gQbVKxLsjLNtkQb0ypErBTdHoTrUK5GugvtFsTLUC9Bvnn92gScU/AAwoUFIw5g+DBitSzZwoQ8UrJKykAtn8QcUvNQzi89mwQdWjQA0kZNn0atejXp1gEBADs=")!
    let source = CGImageSourceCreateIncremental(nil)
    CGImageSourceUpdateData(source, data as CFData, false)
    r.record("before", CGImageSourceGetStatus(source).rawValue)
    CGImageSourceUpdateData(source, data as CFData, true)
    r.record("after", CGImageSourceGetStatus(source).rawValue)
}
