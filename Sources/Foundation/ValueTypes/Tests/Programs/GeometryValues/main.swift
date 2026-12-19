// SPDX-License-Identifier: Apache-2.0
import Foundation

let receiver = GeometryValues()
let x: CGFloat = 1.25
let y: CGFloat = -2.5
let point = CGPoint(x: x, y: y)
let size = CGSize(width: x, height: y)
let vector = CGVector(dx: x, dy: y)
let rect = CGRect(origin: point, size: size)

func checkFields<Value>(_: WritableKeyPath<Value, CGFloat>...) {}
checkFields(\CGPoint.x, \CGPoint.y)
checkFields(\CGSize.width, \CGSize.height)
checkFields(\CGVector.dx, \CGVector.dy)

precondition(receiver.point(point) == CGPoint(x: y, y: x))
precondition(receiver.size(size) == CGSize(width: y, height: x))
precondition(receiver.vector(vector) == CGVector(dx: y, dy: x))
let returned = receiver.rect(rect)
precondition(returned.origin == CGPoint(x: y, y: x) && returned.size == CGSize(width: y, height: x))
precondition(receiver.edge(.minYEdge) == .maxXEdge)
print("checks: 5")
