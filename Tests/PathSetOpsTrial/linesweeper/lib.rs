// SPDX-License-Identifier: Apache-2.0
//! linesweeper behind trial.h. It takes closed curves only, so open subpaths are closed here, and
//! it has no operation that clips an open line.
use kurbo::{BezPath, PathEl, Point};
use linesweeper::{BinaryOp, FillRule, binary_op};

unsafe extern "C" {
    fn malloc(size: usize) -> *mut core::ffi::c_void;
}

fn build(d: &[f64]) -> BezPath {
    let mut path = BezPath::new();
    let (mut i, mut open) = (0, false);
    while i < d.len() {
        let verb = d[i] as usize;
        i += 1;
        let p = |k: usize| Point::new(d[i + 2 * k], d[i + 2 * k + 1]);
        match verb {
            0 => {
                if open {
                    path.close_path();
                }
                path.move_to(p(0));
            }
            1 => path.line_to(p(0)),
            2 => path.quad_to(p(0), p(1)),
            3 => path.curve_to(p(0), p(1), p(2)),
            _ => path.close_path(),
        }
        open = verb != 4 && verb != 0;
        i += 2 * if verb == 4 { 0 } else { verb.max(1) };
    }
    if open {
        path.close_path();
    }
    path
}

#[unsafe(no_mangle)]
pub unsafe extern "C" fn trial_op(
    op: i32,
    a: *const f64,
    na: i32,
    b: *const f64,
    nb: i32,
    even_odd: i32,
    out: *mut *mut f64,
    nout: *mut i32,
) -> i32 {
    if op > 4 {
        return 1;
    }
    let slice = |p: *const f64, n: i32| if n == 0 { &[][..] } else { unsafe { std::slice::from_raw_parts(p, n as usize) } };
    let (first, second) = (build(slice(a, na)), build(slice(b, nb)));
    let rule = if even_odd != 0 { FillRule::EvenOdd } else { FillRule::NonZero };
    let operation = [BinaryOp::Union, BinaryOp::Intersection, BinaryOp::Difference, BinaryOp::Xor, BinaryOp::Union][op as usize];
    let Ok(contours) = binary_op(&first, &second, rule, operation) else { return 2 };
    let mut d: Vec<f64> = Vec::new();
    for contour in contours.contours() {
        let elements = contour.path.elements();
        let start = match elements.first() {
            Some(PathEl::MoveTo(p)) => *p,
            _ => continue,
        };
        for (index, element) in elements.iter().enumerate() {
            let closes = matches!(elements.get(index + 1), None | Some(PathEl::ClosePath));
            match *element {
                PathEl::MoveTo(p) => d.extend([0.0, p.x, p.y]),
                PathEl::LineTo(p) if closes && p == start => {}
                PathEl::LineTo(p) => d.extend([1.0, p.x, p.y]),
                PathEl::QuadTo(p, q) => d.extend([2.0, p.x, p.y, q.x, q.y]),
                PathEl::CurveTo(p, q, r) => d.extend([3.0, p.x, p.y, q.x, q.y, r.x, r.y]),
                PathEl::ClosePath => {}
            }
        }
        d.push(4.0);
    }
    unsafe {
        *nout = d.len() as i32;
        *out = malloc(d.len() * 8 + 8).cast();
        std::ptr::copy_nonoverlapping(d.as_ptr(), *out, d.len());
    }
    0
}
