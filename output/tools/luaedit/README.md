Editing the four big Lua files (FMRules, FMServer, FMView3D, FMClient) outside the project, then putting them in through the Editor.
1. `bash output/tools/luaedit/start.sh` copies them to `w/` (LF).  2. `perl pt.pl <patch>` from `w/` (blocks `@@ file`, `<<<<` old `====` new `>>>>`; every old text must occur exactly once).
3. `bash output/tools/luaedit/mk.sh` checks the syntax and writes `w/out/` (CRLF).  4. `SRC=output/tools/luaedit/w/out bash output/tools/luarun/play/run.sh`.  5. `bash output/tools/luaedit/push.sh` (the Editor's window comes to the front).
