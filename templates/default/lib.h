#ifndef @@NAME_UPPER@@_H
#define @@NAME_UPPER@@_H

#ifdef __cplusplus
extern "C" {
#endif

/* Public API of lib@@NAME@@. Everything declared here can be called from
 * other programs and from tests/. Keep private helpers out of this header. */

int @@NAME_CANON@@_add(int a, int b);
const char *@@NAME_CANON@@_version(void);

#ifdef __cplusplus
}
#endif

#endif /* @@NAME_UPPER@@_H */
