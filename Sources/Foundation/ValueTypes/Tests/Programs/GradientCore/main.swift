// SPDX-License-Identifier: Apache-2.0

var checks = 0
func check(_ condition: Bool, line: UInt = #line) {
    precondition(condition, "gradient check failed at line \(line)")
    checks += 1
}
func near(_ actual: Double?, _ expected: Double) -> Bool {
    guard let actual else { return false }
    return abs(actual - expected) < 1e-12
}
func stop(_ location: Double, _ components: Double...) -> GradientStop {
    GradientStop(location: location, components: components)
}
let ramp = GradientRamp(stops: [stop(0.75, 1, 0), stop(0.25, 0, 1)])!
check(ramp.color(at: 0) == [0, 1])
check(ramp.color(at: 0.375) == [0.25, 0.75])
check(ramp.color(at: 1) == [1, 0])
check(ramp.color(at: -0.1) == nil)
check(ramp.color(at: -0.1, extensionOptions: .before) == [0, 1])
check(ramp.color(at: 1.1, extensionOptions: .after) == [1, 0])
let repeated = GradientRamp(stops: [stop(0.5, 2), stop(1, 5), stop(0, 0), stop(0.5, 4)])!
check(repeated.color(at: 0.25) == [1])
check(repeated.color(at: 0.5) == [2])
check(repeated.color(at: 0.75) == [4.5])
let endpoints = GradientRamp(stops: [stop(0, 0), stop(0, 1), stop(1, 3), stop(1, 4)])!
check(endpoints.color(at: -1, extensionOptions: .before) == nil)
check(endpoints.color(at: 0) == nil)
check(endpoints.color(at: 1, extensionOptions: .after) == [3])
check(endpoints.color(at: 2, extensionOptions: .after) == [3])
check(GradientRamp(stops: [stop(0.4, 0.2)])!.color(at: 0.8) == [0.2])
check(GradientRamp(stops: []) == nil)
check(GradientRamp(stops: [stop(-0.1, 1)]) == nil)
check(GradientRamp(stops: [stop(1.1, 1)]) == nil)
check(GradientRamp(stops: [stop(.nan, 1)]) == nil)
check(GradientRamp(stops: [stop(.infinity, 1)]) == nil)
check(GradientRamp(stops: [stop(0, .nan)]) == nil)
check(GradientRamp(stops: [stop(0, .infinity)]) == nil)
check(GradientRamp(stops: [stop(0, 1), stop(1, 0, 0)]) == nil)
check(GradientExtensions.before.location(1.1) == nil)
check(GradientExtensions.after.location(-0.1) == nil)
check(GradientExtensions([.before, .after]).location(-2) == 0)
check(GradientExtensions([.before, .after]).location(2) == 1)
check(GradientExtensions().location(0.5) == 0.5)
check(GradientExtensions(rawValue: 4).location(-1) == nil)
check(GradientExtensions.before.location(.nan) == nil)
check(GradientExtensions.after.location(.infinity) == nil)
check(GradientExtensions.before.location(-.infinity) == nil)

// Axis (3,4), projection of (1,7) is (3+28)/25.
check(near(GradientGeometry.linear(at: (1, 7), start: (0, 0), end: (3, 4)), 31.0 / 25))
check(near(GradientGeometry.linear(at: (2, 7), start: (1, 2), end: (5, 2)), 0.25))
check(near(GradientGeometry.linear(at: (0, 2), start: (1, 2), end: (5, 2)), -0.25))
// Axis (1,3): the end perpendicular has dot product 10, the start 0.
check(GradientGeometry.linear(at: (-11, 7), start: (0, 0), end: (1, 3)) == 1)
check(GradientGeometry.linear(at: (15, -5), start: (0, 0), end: (1, 3)) == 0)
check(GradientGeometry.linear(at: (0, 1), start: (1, 2), end: (1, 2)) == -1)
check(GradientGeometry.linear(at: (2, 1), start: (1, 2), end: (1, 2)) == 2)
check(GradientGeometry.linear(at: (1, 1), start: (1, 2), end: (1, 2)) == 0)
check(GradientGeometry.linear(at: (.nan, 0), start: (0, 0), end: (1, 0)) == nil)
check(GradientGeometry.linear(at: (0, 0), start: (0, 0), end: (.infinity, 0)) == nil)

// For concentric radii 2 and 6, distance 5 implies t = 3/4.
check(near(GradientGeometry.radial(at: (3, 4), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 6), 0.75))
check(near(GradientGeometry.radial(at: (3, 4), start: (0, 0), startRadius: 6, end: (0, 0), endRadius: -2), 0.25))
check(GradientGeometry.radial(at: (1, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 6) == nil)
check(near(GradientGeometry.radial(at: (1, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 6, extensionOptions: .before), -0.25))
// A contracting eccentric gradient reaches its zero-radius end at t = 1.
check(GradientGeometry.radial(at: (2, 3), start: (0, 0), startRadius: 4, end: (2, 3), endRadius: 0) == 1)
// Concentric radii 7 and 32 reach zero radius at t = -7/25.
check(near(GradientGeometry.radial(at: (0, 0), start: (0, 0), startRadius: 7, end: (0, 0), endRadius: 32, extensionOptions: .before), -7.0 / 25))
check(GradientGeometry.radial(at: (0, 0), start: (0, 0), startRadius: 7, end: (0, 0), endRadius: 32) == nil)
// The eccentric cone with radii 3 and 9 reaches its apex at (-1,-2), t = -1/2.
check(near(GradientGeometry.radial(at: (-1, -2), start: (0, 0), startRadius: 3, end: (2, 4), endRadius: 9, extensionOptions: .before), -0.5))
check(GradientGeometry.radial(at: (-1, -2), start: (0, 0), startRadius: 3, end: (2, 4), endRadius: 9, extensionOptions: .after) == nil)
check(GradientGeometry.radial(at: (0, 0), start: (0, 0), startRadius: 0, end: (2, 3), endRadius: 4) == 0)
// Cylinder: distance two from either center gives t = 1/4 or 3/4.
check(near(GradientGeometry.radial(at: (4, 0), start: (0, 0), startRadius: 2, end: (8, 0), endRadius: 2), 0.75))
check(near(GradientGeometry.radial(at: (8, 0), start: (0, 0), startRadius: 2, end: (8, 0), endRadius: 2), 0.75))
check(near(GradientGeometry.radial(at: (8, 0), start: (0, 0), startRadius: 2, end: (8, 0), endRadius: 2, extensionOptions: .after), 1.25))
check(GradientGeometry.radial(at: (4, 3), start: (0, 0), startRadius: 2, end: (8, 0), endRadius: 2) == nil)
// Cone: the two roots for this point are 5/6 and 7/2.
check(near(GradientGeometry.radial(at: (6, 0), start: (0, 0), startRadius: 1, end: (4, 0), endRadius: 3, extensionOptions: .after), 3.5))
// Each circle of this diagonal cone touches x = -8 at y = 8*t.
check(near(GradientGeometry.radial(at: (-8, 4), start: (0, 0), startRadius: 8, end: (8, 8), endRadius: 16), 0.5))
// The smaller cone touches x = -1 at y = t, including its end circle.
check(near(GradientGeometry.radial(at: (-1, 1), start: (0, 0), startRadius: 1, end: (1, 1), endRadius: 2), 1))
// The point is one unit from the end center and the largest allowed root is 1.
check(near(GradientGeometry.radial(at: (8, 8), start: (0, 0), startRadius: 5, end: (7, 8), endRadius: 1, extensionOptions: .before), 1))
// When the center speed equals the radius speed the quadratic becomes linear.
check(near(GradientGeometry.radial(at: (3, 0), start: (0, 0), startRadius: 1, end: (2, 0), endRadius: 3), 0.5))
// Equal center and radius speeds: the remaining equation is b*t + c = 0.
// For radii 8 and 10 at (-4,7), b = -16 and c = 1.
check(near(GradientGeometry.radial(at: (-4, 7), start: (0, 0), startRadius: 8, end: (2, 0), endRadius: 10, extensionOptions: .after), 1.0 / 16))
// For radii 1 and 3 at (5,0), b = -24 and c = 24.
check(near(GradientGeometry.radial(at: (5, 0), start: (0, 0), startRadius: 1, end: (2, 0), endRadius: 3, extensionOptions: .after), 1))
// The common point (-3,-4) of the radius-5 and radius-15 circles
// satisfies every member of the circle family, so the start color wins.
check(GradientGeometry.radial(at: (-3, -4), start: (0, 0), startRadius: 5, end: (6, 8), endRadius: 15, extensionOptions: .after) == 0)
check(GradientGeometry.radial(at: (0, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 2) == nil)
check(GradientGeometry.radial(at: (0, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 2, extensionOptions: .before) == -1)
check(GradientGeometry.radial(at: (3, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 2, extensionOptions: .after) == 2)
check(GradientGeometry.radial(at: (1, 0), start: (0, 0), startRadius: 0, end: (2, 0), endRadius: 0, extensionOptions: [.before, .after]) == nil)
check(GradientGeometry.radial(at: (.infinity, 0), start: (0, 0), startRadius: 0, end: (1, 0), endRadius: 1) == nil)
check(GradientGeometry.radial(at: (1, 0), start: (0, 0), startRadius: .nan, end: (1, 0), endRadius: 1) == nil)
check(GradientGeometry.radial(at: (1, 0), start: (0, 0), startRadius: 0, end: (1, 0), endRadius: .infinity) == nil)
check(endpoints.color(at: 0.5) == [2])
check(GradientGeometry.radial(at: (2, 0), start: (0, 0), startRadius: 2, end: (0, 0), endRadius: 2) == 0)
check(GradientGeometry.radial(at: (-2, 0), start: (0, 0), startRadius: 2, end: (2, 0), endRadius: 4) == 0)
check(GradientGeometry.radial(at: (-2, 0), start: (0, 0), startRadius: 2, end: (2, 0), endRadius: 4, extensionOptions: [.before, .after]) == 0)
print("checks: \(checks)")
