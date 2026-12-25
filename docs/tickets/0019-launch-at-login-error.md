# 0019: Launch at login failure shows under its switch

**What to build:** When Settings can't change Launch at login, it says so right under the switch: a red warning symbol, "Couldn't change Launch at login." in the normal label colour and the system's message below it in secondary colour. It no longer goes to the status line, so neither the Last.fm section nor the menu shows it. There's no alert, in line with Apple's HIG and [ADR 0004](../adr/0004-status-line.md).

**Blocked by:** None (can start immediately)

**Status:** done

- [x] A failed change shows the message under the switch in General, and the switch shows the actual state
- [x] Only the symbol is red, and the system's message is visible without hovering
- [x] The message clears on the next successful change
- [x] The Last.fm section and the menu don't show it, and changing Launch at login no longer clears a Last.fm failure from the status line
- [x] ADR 0004, the glossary's Status line entry and the coding standards name this exception
