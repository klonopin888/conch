# Conch (klonopin888 fork)

A fork of [alicesaidhi/conch](https://github.com/alicesaidhi/conch) that tracks upstream `main` with a few additions, used in production. Companion helpers live in [klonopin888/conch-utils](https://github.com/klonopin888/conch-utils).

> **AI disclosure:** the changes in this repository were written by Claude, an AI model by Anthropic. The maintainer directed and closely reviewed the work, and it runs in production.

Changes from upstream:

- **Metadata replication**: `set_metadata_snapshot(id, snapshot)` on the server replicates versioned snapshots to clients; `subscribe_metadata(id, fn)` and `get_metadata_snapshot(id)` read them. Useful for argument suggestions backed by server-only data.
- **Exported suggestion ranking**: `rank_suggestions(input, suggestions)` is the UI's ranking (prefix matches first, then edit distance, aliases after their command), exported for custom types. It also matches a suggestion's `text`.
- **Argument count errors**: a server command called with too many or too few arguments reports `missing <name>` or `unexpected argument #n; quote text containing spaces`.
- **Error text for `full-output`**: the forwarded error drops the `Module:line:` prefix.
- **Finite numbers**: `number` and `duration` arguments reject `inf` and `nan`.
- **Strange type ids** must be unique; registering one twice errors.
- **Optional arguments** don't suggest `nil`.
- **Fixes**: `const` replaced with `local` in `static_enum_from_array`; `plugin_api.load` reads the folder it was given.

TypeScript typings (`index.d.ts`) are unchanged from upstream and do not cover these additions.

---

# Conch

Conch is a modern console primarily intended for Roblox. It provides a simple, easy-to-use CLI to allow developers to quickly provide their own commands.
This is organized as a mono-repo, available either through pesde and Wally.

[Documentation](https://alicesaidhi.github.io/conch/) [pesde](https://pesde.dev/packages/alicesaidhi/conch) [wally](https://wally.run/package/alicesaidhi/conch?version=0.2.0)
