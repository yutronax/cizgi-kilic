# Tripo3D araştırması (ChatGPT web, 2026-12-16; canlı arayüz test edilmedi)
- Yol: konsept görsel → Image-to-3D (stil tutarlılığı text-to-3D'den yüksek).
- Konsept: tek karakter, tam vücut, önden ortografik, A-pose (kollar 30–45°), düz nötr gri arka plan, eller/ayaklar görünür, soluk renk, sade geometrik zırh, sert gölge/efekt yok, silah ayrı, mürekkep çizgisi görsele işlenmez (Godot shader). ≥1024 px.
- Ayarlar (ücretsiz): model H2.5 (ücretsiz planda yalnız H2.5 dışa aktarılabiliyor), Stylized/Low Poly varsa, Quad, 2.5–4k quad, Base Color doku, Remove Lighting açık, Rig Humanoid/Mixamo (20 kredi), Export GLB (rig/anim sorunluysa FBX→Blender→GLB).
- Krediler: ücretsiz 200/ay; H2.5 15, quad retopo 10, auto-rig 20.
- Godot: 1 birim = 1 m, boy 1.75–1.9, Y yukarı, pivot ayak ortası, materyali kendi cel ShaderMaterial ile değiştir.
- Palet: #343735 kömür, #505D68 indigo, #777D6A yosun, #B3B09D kemik, #78534A pas, #725052 bordo.
- Lisans: ücretsiz plan çelişkili (ticari olmayan / atıflı); satış öncesi yazılı teyit.

# İlk model (2026-12-16, Claude)
- Konsept: Gemini görsel üretimi (A-pose, gri arka plan, soluk palet) → `samuray_konsept.png`.
- Tripo Studio: Image-to-3D, AI Model H2.5 (30 kredi; H3.5 70), Ultra Mesh kapalı, doku 2K, Triangle, polycount 8000 → 7.962 üçgen, iskelet YOK. Kredi 200 → 170; export hakkı 15 → 14. Görev: studio.tripo3d.ai/workspace/generate/37a1e9db-4d2c-48d6-9d36-6ade0cbf7084
- Otomasyon notları: dosya yükleme = gizli input[type=file] + DataTransfer; Generate düğmesi getByRole(/Generate\s*30/).click(force); indirme Playwright olayına düşmüyor, Edge İndirilenler'e gidiyor.
- Blender: boy 1.0 → 1.8 m, pivot ayak ortası, dönüşümler uygulandı → `blender/tripo/samuray_yaratik.glb` (repoya eklenmedi: lisans kararı bekliyor).
- Açık: iskelet/animasyon yok (Tripo auto-rig 20 kredi ya da Blender); oyuna bağlanmadı; cel malzeme oyunda uygulanacak; doku parlak (PBR) — cel shader ezer.
