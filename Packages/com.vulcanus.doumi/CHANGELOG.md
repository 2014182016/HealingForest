# Changelog

## Unreleased

- Added the bundled EmmyLua Check 0.25.1 Windows x64 executable for `lua.check_syntax`.
- Added release-only checksum verification with `scripts/lsp/Sync-EmmyLuaCheck.ps1`.
- Removed the Lua LSP meta library Project Settings override; consumer projects can configure it through `LuaLspProjectConfiguration.ConfigureMetaLibraryPath(...)`.
- Changed the public `ILuaLanguageServerBackend` async contract from `Task` to `UniTask`; external implementations must update their method return types.
- Integrated the Windows Editor terminal into this package while preserving the `Vulcanus.Doumi.Terminal` assembly and menu behavior.

## 0.2.0

- Replaced the Lua language-server bundle with EmmyLuaLS 0.24.0 for Windows x64.
- Bundled `Tools~/EmmyLuaLs/win-x64/emmylua_ls.exe` with a verified source manifest.
- Added Project Settings overrides for the EmmyLuaLS executable and Lua meta library paths.
- Added `.emmyrc.json` workspace generation and EmmyLuaLS operational logs under `.doumi/lsp/`.

## Migration from LuaLS

- Use the bundled EmmyLuaLS executable; custom executable overrides are no longer supported.
- Keep generated Lua meta files in the existing pipeline output, then call `LuaLspProjectConfiguration.ConfigureMetaLibraryPath(...)` when it is outside the default workspace location.
- Existing `lua_lsp.*` MCP tool names and response contracts remain unchanged.
