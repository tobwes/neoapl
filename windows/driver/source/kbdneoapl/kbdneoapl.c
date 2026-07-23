/*
 * Derived from neo-layout.org / windows/kbdneo2/source/kbdneo2/kbdneo2.c.
 * Original filename: kbdneo2.c
 * Upstream repository: https://git.neo-layout.org/neo/neo-layout/src/branch/master
 * Imported from upstream commit: 59e79d8d
 * Modified for neoapl on 2026-07-17 by Tobias Wessels (wessels.tobias@arcor.de).
 * License: GPL-3.0-or-later, see LICENSE in the repository root.
 */

/****************************************************************************\
 * Module Name: KBDNEOAPL.C
 * Native NeoAPL keyboard layout
\****************************************************************************/

#include <windows.h>
#include "kbd.h"

#include "../kbd_mod.h"
#include "../keysym4utf16.h"
#include "kbdneoapl.h"
#include "../kbd_base.c"


/* **************************************************************************\
 * Spezielle Werte fuer den VK (Spalte 1)
 *     0xff          - Tote Zeichen fuer obige Zeile
 *     0             - Beendet die gesamte Liste
 *
 * Spezielle Werte fuer Attributes (Spalte 2)
 *     CAPLOK    - CAPS-LOCK wirkt auf diese Taste wie SHIFT
 *     KANALOK   - Mod4-LOCK wirkt auf diese Taste wie Mod4
 *
 * Spezielle Werte fuer wch[*]
 *     WCH_NONE      - Keine Belegung
 *     WCH_DEAD      - Totes Zeichen
 *     WCH_LGTR      - Ligatur
 \************************************************************************** */

static ALLOC_SECTION_LDATA VK_TO_WCHARS8 aVkToWch[] = {
  // Reihenfolge der Ebene wie oben ( ALLOC_SECTION_LDATA MODIFIERS CharModifiers = { &aVkToBits[0],) festgelegt
  // | VK        | CapsLock           |unmodified | SHIFT                 | ROYA               | KANA              | KANA+ROYA         | ROYA+Shift        | Ctrl         | Ctrl + Shift |
  // |===========|====================|===========|=======================|====================|===================|===================|===================|==============|==============|
  // Zeile 1
  {VK_OEM_1      ,KANALOK             ,WCH_DEAD   ,degree                 ,WCH_NONE            ,apl_diamond        ,apl_diamondbox     ,WCH_NONE           ,WCH_NONE      ,WCH_NONE      },
  {0xff          ,0                   ,circumflex ,WCH_NONE               ,WCH_NONE            ,WCH_NONE           ,WCH_NONE           ,WCH_NONE           ,WCH_NONE      ,WCH_NONE      },
  {'1'           ,KANALOK             ,'1'        ,exclamationmark        ,WCH_NONE            ,apl_each           ,apl_extra          ,notsign            ,WCH_NONE      ,WCH_NONE      },
  {'2'           ,KANALOK             ,'2'        ,double_quotes          ,twosuperior         ,apl_minus          ,apl_nablatilde     ,logicalor          ,WCH_NONE      ,0x0000        },
  {'3'           ,KANALOK             ,'3'        ,section_sign           ,threesuperior       ,apl_less           ,apl_gradedown      ,logicaland         ,WCH_NONE      ,WCH_NONE      },
  {'4'           ,KANALOK             ,'4'        ,dollar                 ,WCH_NONE            ,apl_lessequal      ,apl_gradeup        ,uptack             ,WCH_NONE      ,WCH_NONE      },
  {'5'           ,KANALOK             ,'5'        ,percent                ,WCH_NONE            ,apl_equal          ,apl_mirror         ,measuredangle      ,WCH_NONE      ,WCH_NONE      }, 
  {'6'           ,KANALOK             ,'6'        ,ampersand              ,cent                ,apl_greaterequal   ,apl_transpose      ,parallelto         ,WCH_NONE      ,infoseparator2 },
  {'7'           ,KANALOK             ,'7'        ,forwardslash           ,yen                 ,apl_greater        ,apl_circminus      ,rightarrow         ,WCH_NONE      ,WCH_NONE      },
  {'8'           ,KANALOK             ,'8'        ,left_parenthesis       ,singlelowquotemark  ,apl_notequal       ,apl_circstar       ,infinity           ,WCH_NONE      ,WCH_NONE      },
  {'9'           ,KANALOK             ,'9'        ,right_parenthesis      ,leftsinglequotemark ,apl_or             ,apl_ortilde        ,variation          ,WCH_NONE      ,WCH_NONE      },
  {'0'           ,KANALOK             ,'0'        ,equals                 ,rightsinglequotemark,apl_and            ,apl_andtilde       ,emptyset           ,WCH_NONE      ,WCH_NONE      },
  {VK_OEM_MINUS  ,KANALOK             ,ssharp     ,questionmark           ,WCH_NONE            ,apl_times          ,apl_exclam         ,jot                ,_escape        ,WCH_NONE      },
  {VK_OEM_2      ,0                   ,WCH_DEAD   ,WCH_DEAD               ,WCH_NONE            ,apl_divide         ,apl_matdivide      ,WCH_DEAD           ,WCH_NONE      ,WCH_NONE      },
  {0xff          ,0                   ,acute      ,grave                  ,WCH_NONE            ,WCH_NONE           ,rhotichook         ,'.'                ,WCH_NONE      ,WCH_NONE      },

  // Zeile 2
  {'X'           ,CAPLOK | KANALOK   ,'x'        ,'X'                     ,eurosym             ,apl_question       ,WCH_NONE          ,doublestruck_q      ,WCH_NONE      ,WCH_NONE      },
  {'V'           ,CAPLOK | KANALOK   ,'v'        ,'V'                     ,underscore          ,apl_omega          ,WCH_NONE          ,Greek_OMEGA        ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Seite runter sein (AHK?)
  {'L'           ,CAPLOK | KANALOK   ,'l'        ,'L'                     ,leftsquarebracket   ,apl_element_of     ,apl_elementscore  ,thereexists         ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Pfeil rechts sein (AHK?)
  {'C'           ,CAPLOK | KANALOK   ,'c'        ,'C'                     ,rightsquarebracket  ,apl_rho            ,WCH_NONE          ,doublestruck_r      ,WCH_NONE      ,WCH_NONE      },
  {'W'           ,CAPLOK | KANALOK   ,'w'        ,'W'                     ,circumflex          ,apl_tilde          ,apl_tildeeach     ,partialderivative   ,WCH_NONE      ,WCH_NONE      },
  {'K'           ,CAPLOK | KANALOK   ,'k'        ,'K'                     ,exclamationmark     ,apl_arrow_up       ,WCH_NONE          ,doublestruck_z      ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Undo sein (AHK?)
  {'H'           ,CAPLOK | KANALOK   ,'h'        ,'H'                     ,less                ,apl_arrow_down     ,WCH_NONE          ,includedin          ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Pos 1 sein (AHK?)
  {'G'           ,CAPLOK | KANALOK   ,'g'        ,'G'                     ,greater             ,apl_iota           ,apl_iotascore     ,integral            ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Pfeil links sein (AHK?)
  {'F'           ,CAPLOK | KANALOK   ,'f'        ,'F'                     ,equals              ,apl_circle         ,apl_circleeach    ,elementof           ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Ende sein (AHK?)
  {'Q'           ,CAPLOK | KANALOK   ,'q'        ,'Q'                     ,ampersand           ,apl_ast            ,apl_stareach      ,Greek_PI            ,WCH_NONE      ,WCH_NONE      }, //Kana: '\r' vom AHK bernommen
  {VK_OEM_3      ,CAPLOK | KANALOK   ,ssharp     ,0x1E9E                  ,slong               ,apl_arrow_left     ,apl_quadapo       ,union                ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Esc sein (AHK?)
  {VK_OEM_4      ,CAPLOK | KANALOK   ,plus       ,asterisk                ,slong               ,apl_arrow_right    ,apl_zilde         ,union                ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Esc sein (AHK?)

  // Zeile 3
  {'U'           ,CAPLOK | KANALOK   ,'u'        ,'U'                     ,backslash           ,apl_alpha          ,WCH_NONE          ,forall              ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Pfeil runter sein (AHK?)
  {'I'           ,CAPLOK | KANALOK   ,'i'        ,'I'                     ,forwardslash        ,apl_max            ,WCH_NONE          ,Greek_SIGMA         ,WCH_NONE      ,WCH_NONE      },
  {'A'           ,CAPLOK | KANALOK   ,'a'        ,'A'                     ,left_curly_bracket  ,apl_min            ,WCH_NONE          ,Greek_DELTA         ,WCH_NONE      ,WCH_NONE      },
  {'E'           ,CAPLOK | KANALOK   ,'e'        ,'E'                     ,right_curly_bracket ,apl_underscore     ,WCH_NONE          ,Greek_PHI           ,WCH_NONE      ,WCH_NONE      },
  {'O'           ,CAPLOK | KANALOK   ,'o'        ,'O'                     ,asterisk            ,apl_nabla          ,WCH_NONE          ,Greek_GAMMA         ,WCH_NONE      ,WCH_NONE      },
  {'S'           ,CAPLOK | KANALOK   ,'s'        ,'S'                     ,questionmark        ,apl_delta          ,WCH_NONE          ,Greek_PSI           ,WCH_NONE      ,WCH_NONE      },
  {'N'           ,CAPLOK | KANALOK   ,'n'        ,'N'                     ,left_parenthesis    ,apl_circ_small     ,apl_oeach         ,Greek_THETA        ,WCH_NONE      ,infoseparator1},
  {'R'           ,CAPLOK | KANALOK   ,'r'        ,'R'                     ,right_parenthesis   ,apl_apo            ,WCH_NONE          ,multiply           ,WCH_NONE      ,WCH_NONE      },
  {'T'           ,CAPLOK | KANALOK   ,'t'        ,'T'                     ,minus               ,apl_quad           ,apl_thinquad      ,Greek_LAMDA        ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Pfeil hoch sein (AHK?)
  {'D'           ,CAPLOK | KANALOK   ,'d'        ,'D'                     ,colon               ,apl_exec           ,apl_match         ,intersection        ,WCH_NONE      ,WCH_NONE      }, //Kana: '\t' vom AHK bernommen
  {'Y'           ,CAPLOK | KANALOK   ,'y'        ,'Y'                     ,at                  ,apl_format         ,apl_notmatch      ,alefsymbol           ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Einfgen sein (AHK?)
  {VK_OEM_2      ,CAPLOK | KANALOK   ,numbersign ,apostrophe              ,WCH_NONE            ,apl_stop           ,apl_tlie          ,alefsymbol           ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Einfgen sein (AHK?)

  // Zeile 4
  {VK_OEM_102    ,CAPLOK | KANALOK   ,less       ,greater                 ,WCH_NONE            ,WCH_NONE           ,WCH_NONE          ,union               ,WCH_NONE      ,WCH_NONE      }, // ungenutzt; <LSGT> ist in kbdneoapl.h als KANA-Levelschalter gemappt
  {VK_OEM_5      ,CAPLOK | KANALOK   ,udiaeresis ,Udiaeresis              ,numbersign          ,apl_subset         ,apl_subseteq      ,nabla              ,infoseparator4      ,WCH_NONE      },
  {VK_OEM_6      ,CAPLOK | KANALOK   ,odiaeresis ,Odiaeresis              ,dollar              ,apl_superset       ,apl_superseteq    ,Greek_XI           ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Seite hoch sein (AHK?)
  {VK_OEM_7      ,CAPLOK | KANALOK   ,adiaeresis ,Adiaeresis              ,vertical_line       ,apl_section        ,WCH_NONE          ,doublestruck_c     ,WCH_NONE      ,WCH_NONE      }, //WCH_NONE sollte Entfernen sein (AHK?)
  {'P'           ,CAPLOK | KANALOK   ,'p'        ,'P'                     ,tilde               ,apl_union          ,WCH_NONE          ,radical            ,WCH_NONE      ,WCH_NONE      }, //Kana: '\b' vom AHK bernommen
  {'Z'           ,CAPLOK | KANALOK   ,'z'        ,'Z'                     ,grave               ,apl_tdown          ,WCH_NONE          ,doublearrowleft     ,WCH_NONE      ,WCH_NONE      },
  {'B'           ,CAPLOK | KANALOK   ,'b'        ,'B'                     ,plus                ,apl_t              ,WCH_NONE          ,doublestruck_n      ,WCH_NONE      ,WCH_NONE      },
  {'M'           ,CAPLOK | KANALOK   ,'m'        ,'M'                     ,percent             ,apl_bar            ,WCH_NONE          ,ifonlyif            ,WCH_NONE      ,WCH_NONE      },
  {VK_OEM_COMMA  ,KANALOK            ,comma      ,endash                  ,double_quotes       ,apl_comment        ,apl_commadash     ,implies             ,WCH_NONE      ,WCH_NONE      },
  {VK_OEM_PERIOD ,KANALOK            ,period     ,enfilledcircbullet      ,apostrophe          ,apl_filterrow      ,apl_nablascore    ,arrowfrombarright   ,WCH_NONE      ,WCH_NONE      },
  {'J'           ,CAPLOK | KANALOK   ,'j'        ,'J'                     ,semicolon           ,apl_concatrow      ,apl_variant       ,arrowfrombarright ,WCH_NONE      ,WCH_NONE      },

  // Sondertasten
  {VK_TAB        ,0                  ,_tab       ,_tab                    ,WCH_DEAD            ,_tab               ,_tab              ,_tab                ,WCH_NONE      ,WCH_NONE      },
  {0xff          ,0                  ,WCH_NONE   ,WCH_NONE                ,Multi_key           ,WCH_NONE           ,WCH_NONE          ,WCH_NONE            ,WCH_NONE      ,WCH_NONE      },
  {VK_SPACE      ,KANALOK            ,_space     ,_space                  ,_space              ,'0'                ,nobreakspace      ,nnobreakspace       ,_space         ,WCH_NONE      },
  {VK_BACK       ,0                  ,_back      ,_back                   ,_back               ,_back              ,_back             ,_back                ,delete        ,WCH_NONE      },
  {VK_ESCAPE     ,0                  ,_escape    ,_escape                 ,_escape             ,_escape            ,_escape           ,_escape             ,_escape        ,WCH_NONE      },
  {VK_RETURN     ,0                  ,_return    ,_return                 ,_return             ,_return            ,_return           ,_return             ,_linefeed     ,WCH_NONE      },
  {VK_CANCEL     ,0                  ,endoftext  ,endoftext               ,WCH_NONE            ,WCH_NONE           ,WCH_NONE          ,WCH_NONE            ,endoftext     ,WCH_NONE      },

  {0             ,0                  ,0          ,0                       ,0                   ,0                  ,0                 ,0               }
}; 

// Hier muessen die verwendeten WChar_Tables vorkommen; Numpad MUSS letzte Zeile sein.
// Die Funktion VkKeyScan() versucht, zu einem Zeichen den zugehoerigen Virtual Key
// und Modifier zu finden. Die Numpad-Definition muss zum Schluss kommen, damit Zeichen
// wie '0' als vom Hauptfeld kommend interpretiert werden, falls dort vorhanden.
static ALLOC_SECTION_LDATA VK_TO_WCHAR_TABLE aVkToWcharTable[] = {
    {  (PVK_TO_WCHARS1)aVkToWch, 8, sizeof(aVkToWch[0]) },
    {  (PVK_TO_WCHARS1)aVkToWch4, 4, sizeof(aVkToWch4[0]) },
    {                       NULL, 0, 0                    },
};


/* **************************************************************************\
* aKeyNames[], aKeyNamesExt[]  - Virtual Scancode to Key Name tables
*
* Table attributes: Ordered Scan (by scancode), null-terminated
*
* Nur fuer Tasten, die keine Zeichen erzeugen, Tasten die Zeichen erzeugen
* werden danach benannt
\************************************************************************** */

static ALLOC_SECTION_LDATA VSC_LPWSTR aKeyNames[] = {
    0x01,    L"ESC",
    0x0e,    L"R\x00DC" L"CKTASTE",
    0x0f,    L"TABULATOR",
    0x1c,    L"EINGABE",
    0x1d,    L"STRG",
    0x2a,    L"UMSCHALT",
    0x2b,    L"MOD 3 RECHTS",
    0x36,    L"UMSCHALT RECHTS",
    0x37,    L"* (ZEHNERTASTATUR)",
    0x38,    L"ALT",
    0x39,    L"LEER",
    0x3a,    L"MOD 3 LINKS",
    0x3b,    L"F1",
    0x3c,    L"F2",
    0x3d,    L"F3",
    0x3e,    L"F4",
    0x3f,    L"F5",
    0x40,    L"F6",
    0x41,    L"F7",
    0x42,    L"F8",
    0x43,    L"F9",
    0x44,    L"F10",
    0x45,    L"PAUSE",
    0x46,    L"ROLLEN-FESTSTELL",
    0x47,    L"7 (ZEHNERTASTATUR)",
    0x48,    L"8 (ZEHNERTASTATUR)",
    0x49,    L"9 (ZEHNERTASTATUR)",
    0x4a,    L"- (ZEHNERTASTATUR)",
    0x4b,    L"4 (ZEHNERTASTATUR)",
    0x4c,    L"5 (ZEHNERTASTATUR)",
    0x4d,    L"6 (ZEHNERTASTATUR)",
    0x4e,    L"+ (ZEHNERTASTATUR)",
    0x4f,    L"1 (ZEHNERTASTATUR)",
    0x50,    L"2 (ZEHNERTASTATUR)",
    0x51,    L"3 (ZEHNERTASTATUR)",
    0x52,    L"0 (ZEHNERTASTATUR)",
    0x53,    L"KOMMA (ZEHNERTASTATUR)",
    0x56,    L"MOD 4 LINKS",
    0x57,    L"F11",
    0x58,    L"F12",
    0   ,    NULL
};


static ALLOC_SECTION_LDATA VSC_LPWSTR aKeyNamesExt[] = {
    0x1c,    L"EINGABE (ZEHNERTASTATUR)",
    0x1d,    L"STRG-RECHTS",
    0x35,    L"/ (ZEHNERTASTATUR)",
    0x37,    L"DRUCK",
    0x38,    L"MOD 4 RECHTS",
    0x45,    L"NUM-FESTSTELL",
    0x46,    L"UNTBR",
    0x47,    L"POS1",
    0x48,    L"NACH-OBEN",
    0x49,    L"BILD-NACH-OBEN",
    0x4b,    L"NACH-LINKS",
    0x4d,    L"NACH-RECHTS",
    0x4f,    L"ENDE",
    0x50,    L"NACH-UNTEN",
    0x51,    L"BILD-NACH-UNTEN",
    0x52,    L"EINFG",
    0x53,    L"ENTF",
    0x54,    L"<00>",
    0x56,    L"HILFE",
    0x5b,    L"LINKE WINDOWS",
    0x5c,    L"RECHTE WINDOWS",
    0x5d,    L"ANWENDUNG",
    0   ,    NULL
};


static ALLOC_SECTION_LDATA DEADKEY_LPWSTR aKeyNamesDead[] = {
//Tottaste 1 (links neben 1)
 L"^"         L"ZIRKUMFLEX",
    L"\x02C7"    L"HATSCHEK",
    L"\x21bb"    L"DREHEN", 
 L"\x02d9"    L"PUNKT_DARUEBER", 
 L"\x02de"    L"RHOTIC_HOOK", 
    L"\x002E"    L"PUNKT_DARUNTER",

//Tottaste 2 (links neben Ruecktaste)
    L"\x0060"    L"GRAVIS",
    L"\x00B8"    L"CEDILLE",
    L"\x02DA"    L"RING",
    L"\x00A8"    L"TREMA",
    L"\x1ffe"    L"SPIRITUS_ASPER",
    L"\x00AF"    L"MAKRON",

//Tottaste 3 (rechts neben �ߓ)
    L"\x00B4"    L"AKUT",
    L"\x007E"    L"TILDE",
    L"\x002D"    L"QUERSTRICH",
    L"\x02DD"    L"DOPPEL_AKUT", 
    L"\x1fbf"    L"SPIRITUS_LENIS",
    L"\x02D8"    L"BREVE",    
    NULL
};


static ALLOC_SECTION_LDATA KBDTABLES KbdTables = {
// Modifier keys
    &CharModifiers,

 
// Characters tables
    aVkToWcharTable,

 
// Diakritika vorhanden
    aDeadKey,

 
// Namen der Keys
    aKeyNames,
    aKeyNamesExt,
    aKeyNamesDead,

 
// Scancodes zu Virtual Keys
    ausVK,
    sizeof(ausVK) / sizeof(ausVK[0]),
    aE0VscToVk,
    aE1VscToVk,

 
// Kein Rechtes Alt daher AltGr auskommentiert
//   MAKELONG(KLLF_ALTGR, KBD_VERSION),
    0,
 
// keine Ligaturen
    0,
    0,
    NULL
};


PKBDTABLES KbdLayerDescriptor(VOID)
{
    return &KbdTables;
}
