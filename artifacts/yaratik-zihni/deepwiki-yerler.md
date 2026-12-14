## Answer

You’re asking for the change locations in the EVREN tests and the Godot game’s creature/wave integration; the supplied snippets pinpoint the test edits, but do not expose the implementation bodies in `main.gd` or the AI scripts. 

1. **EVREN Dictionary equality tests:** `godot/tests/calistir.gd`, `_evren_testleri()` around lines **1012–1031**. `AC_S1`, `AC_18_oyuncu_adi_varsayilan_prompt_disi`, `AC_S5`, and both `AC_14` timeout cases are in `ALT_KUME_VAKALAR` around **1034**; that helper checks expected keys rather than requiring exact Dictionary equality. 

2. **Faz 1 timing-sensitive `0.149` vs `0.15` tests:** the exact test function and line are **not shown** in the provided context. `HANDOFF.md` identifies the required fix as a `1e-3` tolerance or injected time, but does not name the test location. 

3. **Creature spawning and HUD label for `Dalga N`:** `godot/main.gd`, wave/spawn logic around **120–170**; the HUD creation/update point is also in `main.gd`, but its function and line are **not shown**. `godot/tests/calistir.gd::_dalga_testleri()` around **1048–1058** exercises wave progression; it is test code, not the runtime spawn implementation. 

4. **Game-code invocation of `evren_komutan`:** `godot/main.gd`, wave-start orchestration around **120–170**; the specific caller function name is **not visible** in the supplied code. The test-side helper is `godot/tests/calistir.gd::_evren_komutan()` around **989–994**, which creates the script instance for tests. 

5. **Creature thought and host-player perception:** thought rendering is in `godot/ai/yaratik_ajan.gd`, around **80–110**; runtime host integration is in `godot/main.gd` (the exact function/line is not shown). The real-scene test registers player `1` via `_oyuncu_ekle(1)` and calls `yaratik_zihni_adim()` in `godot/tests/calistir.gd` around **975–985**. 

## Notes

The provided context gives approximate `main.gd` and AI line ranges through the wiki, but not the corresponding source bodies; exact implementation function names beyond those visible in the tests cannot be verified here. 

View this search on DeepWiki: https://deepwiki.com/search/d8b9308a-00b2-4ecf-a2e0-b4990ce5a143
