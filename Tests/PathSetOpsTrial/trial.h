// SPDX-License-Identifier: Apache-2.0
// The C++ backends' interface. A path is a sequence of doubles: a verb (0 move, 1 line,
// 2 quadratic, 3 cubic, 4 close), then the coordinates of its points.
#pragma once
#ifdef __cplusplus
extern "C" {
#endif
// 0: done (*out is malloc'ed), 1: the library has no such operation, 2: the operation failed.
int trial_op(int op, const double *a, int na, const double *b, int nb, int evenOdd, double **out, int *nout);
#ifdef __cplusplus
}
#endif
