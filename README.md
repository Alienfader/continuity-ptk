# Continuity Portable Test Kit

Black-box test harness for the [Continuity](https://marketplace.visualstudio.com/items?itemName=hackerware.continuity-ultimate)
VS Code extension. Runs every advertised MCP tool over real stdio, plus CLI,
storage-integrity, security, and protocol suites, against a real installed
extension — or against a VSIX fetched straight from the marketplace.

## Quick start (clean machine, one line)

macOS / Linux / WSL:

```sh
curl -fsSL https://github.com/alienfader/continuity-ptk/releases/latest/download/bootstrap.sh | sh
```

Windows PowerShell:

```powershell
irm https://github.com/alienfader/continuity-ptk/releases/latest/download/bootstrap.ps1 | iex
```

The bootstrap installs Node user-level if missing, fetches the latest kit, and
runs it with `--heal`: if no installed Continuity extension is found, the kit
downloads the latest marketplace VSIX and tests that instead (VS Code is not
required).

## Direct usage (Node >= 18.17 present)

```sh
node run-tests.js                  # test the installed extension
node run-tests.js --vsix <file>    # test a local VSIX
node run-tests.js --marketplace    # test the latest marketplace release
node run-tests.js --filter <name>  # one suite (skips the coverage gate)
node run-tests.js --json <file>    # machine-readable report
```

Exit 0 requires every suite passing AND every advertised MCP tool exercised.
All suites run in throwaway temp workspaces; your real data is never touched.

## License state

Sandboxes mirror the license state of the host machine's Continuity install.
On an unlicensed install some quota-related behaviors reflect the free tier —
that is the product behaving as designed, not a kit failure.
