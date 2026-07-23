/*
 * Derived from neo-layout.org / windows/kbdneo2/source/kbdneo2/kbdneo2.h.
 * Original filename: kbdneo2.h
 * Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
 * Imported from upstream commit: 59e79d8d
 * Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de).
 * License: GPL-3.0-or-later, see LICENSE in the repository root.
 */

/****************************** Module Header ******************************\
* Module Name: KBDNEO2.H
* Header fuer das deutsche NeoAPL-Layout
\***************************************************************************/
// basiert auf den in der kbd.h definierten KBD-Type 4
#define KBD_TYPE 4

// kbd.h einschlie|en
#include "kbd.h"
#include <dontuse.h>


/* **************************************************************************************************************\
* 
*       +---+ +---------------+ +---------------+ +---------------+   +--------------+                       
*       |T01| |F1 |F2 |F3 |F4 | |F5 |F6 |F7 |F8 | |F9 |F10|F11|F12|   |Druk|Roll|Paus|                       
*       +---+ +---------------+ +---------------+ +---------------+   +--------------+                       
*       +---------------------------------------------------------+   +--------------+   +---------------+   
*       |T29|T02|T03|T04|T05|T06|T07|T08|T09|T0A|T0B|T0C|T0D| T0E |   |Einf|Pos1|PgUp|   |Num| / | * | - |   
*       |---------------------------------------------------------|   |--------------|   +---+---+---+---|   
*       |T0F|T10|T11|T12|T13|T14|T15|T16|T17|T18|T19|T1A|T1B| Ret |   |Entf|Ende|PgDn|   | 7 | 8 | 9 |   |   
*       |-----------------------------------------------------+   |   +--------------+   +---+---+---|   |   
*       | T3A |T1E|T1F|T20|T21|T22|T23|T24|T25|T26|T27|T28|T2B|   |                      | 4 | 5 | 6 | + |   
*       |---------------------------------------------------------|        +----+        +---+---+---+---|   
*       |T2A |T56|T2C|T2D|T2E|T2F|T30|T31|T32|T33|T34|T35| T36    |        | Up |        | 1 | 2 | 3 |   |   
*       |---------------------------------------------------------|   +----+----+----+   +-------+---|   |   
*       | Str | Fe | Al |     Leerzeichen    |X38 | Fe | Me | Str |   |Left|Down| Re.|   | 0     | , |Ent|   
*       +---------------------------------------------------------+   +--------------+   +---------------+   
* 
* 
*       +---+ +---------------+ +---------------+ +---------------+   +--------------+                       
*       |   | |   |   |   |   | |   |   |   |   | |   |   |   |   |   |Druk|Roll|Paus|                       
*       +---+ +---------------+ +---------------+ +---------------+   +--------------+                       
*       +---------------------------------------------------------+   +--------------+   +---------------+   
*       |   |   |   |   |   |   |   |   |   |   |   |   |   |     |   |Einf|Pos1|PgUp|   |Num| / | * | - |   
*       |---------------------------------------------------------|   |--------------|   +---+---+---+---|   
*       |    |   |   |   |   |   |   |   |   |   |   |   |   |    |   |Entf|Ende|PgDn|   | 7 | 8 | 9 |   |   
*       |-----------------------------------------------------+   |   +--------------+   +---+---+---|   |   
*       | M3  |   |   |   |   |   |   |   |   |   |   |   | M3|   |                      | 4 | 5 | 6 | + |
*       |---------------------------------------------------------|        +----+        +---+---+---+---|   
*       |    | M4|   |   |   |   |   |   |   |   |   |   |        |        | Up |        | 1 | 2 | 3 |   |
*       |---------------------------------------------------------|   +----+----+----+   +-------+---|   |   
*       |     |    |    |                    | M4 |    |    |     |   |Left|Down| Re.|   | 0     | , |Ent|   
*       +---------------------------------------------------------+   +--------------+   +---------------+  
* 
\************************************************************************************************************** */

// M3 = OEM_102
// M4 = OEM_8

// Key-redirection for APL Keyboard

#undef T01
#define T01 VK_ESCAPE
#undef F1
#define F1 VK_F1
#undef F2
#define F2 VK_F2
#undef F3
#define F3 VK_F3
#undef F4
#define F4 VK_F4
#undef F5
#define F5 VK_F5
#undef F6
#define F6 VK_F6
#undef F7
#define F7 VK_F7
#undef F8
#define F8 VK_F8
#undef F9
#define F9 VK_F9
#undef F10
#define F10 VK_F10
#undef F11
#define F11 VK_F11
#undef F12
#define F12 VK_F12
#undef T29
#define T29 VK_OEM_1
#undef T02
#define T02 '1'
#undef T03
#define T03 '2'
#undef T04
#define T04 '3'
#undef T05
#define T05 '4'
#undef T06
#define T06 '5'
#undef T07
#define T07 '6'
#undef T08
#define T08 '7'
#undef T09
#define T09 '8'
#undef T0A
#define T0A '9'
#undef T0B
#define T0B '0'
#undef T0C
#define T0C VK_OEM_MINUS
#undef T0D
#define T0D VK_OEM_2
#undef T0E
#define T0E VK_BACK
#undef T0F
#define T0F VK_TAB
#undef T10
#define T10 'X'
#undef T11
#define T11 'V'
#undef T12
#define T12 'L'
#undef T13
#define T13 'C'
#undef T14
#define T14 'W'
#undef T15
#define T15 'K'
#undef T16
#define T16 'H'
#undef T17
#define T17 'G'
#undef T18
#define T18 'F'
#undef T19
#define T19 'Q'
#undef T1A
#define T1A VK_OEM_3
#undef T1B
#define T1B VK_OEM_4
#undef T3A
#define T3A VK_CAPITAL
#undef T1E
#define T1E 'U'
#undef T1F
#define T1F 'I'
#undef T20
#define T20 'A'
#undef T21
#define T21 'E'
#undef T22
#define T22 'O'
#undef T23
#define T23 'S'
#undef T24
#define T24 'N'
#undef T25
#define T25 'R'
#undef T26
#define T26 'T'
#undef T27
#define T27 'D'
#undef T28
#define T28 'Y'
#undef T2B
#define T2B VK_OEM_102
#undef T2A
#define T2A VK_LSHIFT
#undef T56
#define T56 VK_OEM_8
#undef T2C
#define T2C VK_OEM_5
#undef T2D
#define T2D VK_OEM_6
#undef T2E
#define T2E VK_OEM_7
#undef T2F
#define T2F 'P'
#undef T30
#define T30 'Z'
#undef T31
#define T31 'B'
#undef T32
#define T32 'M'
#undef T33
#define T33 VK_OEM_COMMA
#undef T34
#define T34 VK_OEM_PERIOD
#undef T35
#define T35 'J'
#undef T36
#define T36 VK_RSHIFT

#undef  X38
#define X38 VK_OEM_8 // Mod 4
#undef  T3A
#define T3A VK_OEM_102 // Mod 3
