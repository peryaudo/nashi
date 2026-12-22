// SPDX-License-Identifier: Apache-2.0
//! flo_curves behind trial.h. Its paths hold cubics only, so lines and quadratics go in as cubics
//! and a cubic that is a straight line at even speed comes out as a line. Its operations take no
//! fill rule; normalizing uses the one of its two overlap removals that matches the rule. It has no
//! operation that clips an open line.
use flo_curves::Coord2;
use flo_curves::bezier::path::{
    SimpleBezierPath, path_add, path_intersect, path_remove_interior_points, path_remove_overlapped_points, path_sub,
};

unsafe extern "C" {
    fn malloc(size: usize) -> *mut core::ffi::c_void;
}

fn mix(a: Coord2, b: Coord2, t: f64) -> Coord2 {
    Coord2(a.0 + (b.0 - a.0) * t, a.1 + (b.1 - a.1) * t)
}

fn build(d: &[f64]) -> Vec<SimpleBezierPath> {
    let mut paths: Vec<SimpleBezierPath> = Vec::new();
    let mut current = Coord2(0.0, 0.0);
    let mut start = current;
    let line = |from: Coord2, to: Coord2| (mix(from, to, 1.0 / 3.0), mix(from, to, 2.0 / 3.0), to);
    let close = |paths: &mut Vec<SimpleBezierPath>, from: Coord2, to: Coord2| {
        if let Some(path) = paths.last_mut() {
            if from != to {
                path.1.push(line(from, to));
            }
        }
    };
    let mut i = 0;
    while i < d.len() {
        let verb = d[i] as usize;
        i += 1;
        let p = |k: usize| Coord2(d[i + 2 * k], d[i + 2 * k + 1]);
        match verb {
            0 => {
                close(&mut paths, current, start);
                current = p(0);
                start = current;
                paths.push((current, Vec::new()));
            }
            1 => {
                if let Some(path) = paths.last_mut() {
                    path.1.push(line(current, p(0)));
                }
                current = p(0);
            }
            2 => {
                if let Some(path) = paths.last_mut() {
                    path.1.push((mix(current, p(0), 2.0 / 3.0), mix(p(1), p(0), 2.0 / 3.0), p(1)));
                }
                current = p(1);
            }
            3 => {
                if let Some(path) = paths.last_mut() {
                    path.1.push((p(0), p(1), p(2)));
                }
                current = p(2);
            }
            _ => {
                close(&mut paths, current, start);
                current = start;
            }
        }
        i += 2 * if verb == 4 { 0 } else { verb.max(1) };
    }
    close(&mut paths, current, start);
    paths.retain(|path| !path.1.is_empty());
    paths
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
    let (da, db) = (slice(a, na), slice(b, nb));
    if da.iter().chain(db).any(|v| !v.is_finite()) {
        return 2;
    }
    let (first, second) = (build(da), build(db));
    let accuracy = 0.01;
    let result: Vec<SimpleBezierPath> = match op {
        0 => path_add(&first, &second, accuracy),
        1 => path_intersect(&first, &second, accuracy),
        2 => path_sub(&first, &second, accuracy),
        3 => {
            let (left, right): (Vec<SimpleBezierPath>, Vec<SimpleBezierPath>) =
                (path_sub(&first, &second, accuracy), path_sub(&second, &first, accuracy));
            path_add(&left, &right, accuracy)
        }
        _ if even_odd != 0 => path_remove_overlapped_points(&first, accuracy),
        _ => path_remove_interior_points(&first, accuracy),
    };
    let mut d: Vec<f64> = Vec::new();
    for (start, curves) in &result {
        d.extend([0.0, start.0, start.1]);
        let mut from = *start;
        for (index, (c1, c2, to)) in curves.iter().enumerate() {
            let straight = |p: Coord2, t: f64| {
                let q = mix(from, *to, t);
                (p.0 - q.0).hypot(p.1 - q.1) < 1e-6
            };
            if straight(*c1, 1.0 / 3.0) && straight(*c2, 2.0 / 3.0) {
                if !(index + 1 == curves.len() && *to == *start) {
                    d.extend([1.0, to.0, to.1]);
                }
            } else {
                d.extend([3.0, c1.0, c1.1, c2.0, c2.1, to.0, to.1]);
            }
            from = *to;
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
