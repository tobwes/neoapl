/* COPYRIGHT NOTICE */
/* Derived from neo-layout.org / windows/kbdneo2/source/kbd_mod.h. */
/* Original filename: kbd_mod.h */
/* Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master */
/* Imported from upstream commit: 59e79d8d */
/* Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de). */
/* License: GPL-3.0-or-later, see LICENSE in the repository root. */

/**************************************************************************** \
* Module Name: KBD_MOD.H
* Änderungen an der KBD.H für Neo 2.0 oder darauf basierende Layouts
\****************************************************************************/

#undef DEADTRANS
#define DEADTRANS(accent, ch, comp, flags) { MAKELONG(ch, accent), comp, flags}
