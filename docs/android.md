# La version Android 1.2.0

Ce qu'on sait du jeu Android d'origine, d'après le pseudo-C de sa bibliothèque `libcocos2dlua.so` et ses fichiers texte (`decompiled/Android/` ; voir `Tools/Android/decompile.bat`). Les adresses et les décalages sont ceux de la bibliothèque ARM ; ils servent de repères pour relire le code d'origine. Les chemins `game/…` partent de `Nanaca-Crash-Android/src/`.

## Démarrage (AppDelegate)

- Scène : 320 points de haut ; largeur = 320 × proportions de l'écran (480 en 3:2, ~569 en 16:9). Politique d'affichage 2 (SHOW_ALL).
- Images HD (dossier `hd`, facteur 2) si l'écran fait au moins 720 px de haut, sinon `sd`.
- `CCTextResource` (string.xml) clé de démarrage → scène : 0 splash, 1 jeu, 2 options, 3 galerie, 4 test, 5 tutoriel, autre : titre.
- Feuilles chargées au démarrage : deux plist (à relever).

## Titre (SceneTitle + SceneTitle.lua) — porté dans `game/title.rs`

- SceneSplash précharge et passe tout de suite au titre (entrée 0).
- ResourceLoader : 9 armatures (nanaca, miki, touko, kiri, misato, youko, youko_block, sakuraba, tomoki) avec la feuille du skin (merge, merge_summer, merge_firework), puis 55 sons un par image (liste lue dans le .so, table @007060e4) ; avancement ½ + ½ → onPreload.
- onTitleShown : bgm0 en boucle si rien ne joue ; à l'arrivée animée, voix spvoiceogg/titlecall01..07 au hasard ; ensuite boutons Google+, Kamcord, Twitter, boutique (retirés).
- replaceSceneFromNumber : 0 jeu (tutoriel si is_first_game), 1 options, 2 galerie (CCTransitionCrossFade 0.6), 3/10/100 publicités.
- SkinResource (« last_summer » via « (int)&DAT_x + DAT_y ») : merge_summer, c_taichifly_summer.png, taichi_stand_summer.png, contact_summer.png, tinu.png (ovni).
- GameOption : clés CCUserDefault best_record, effect_volume (0.5), sound_volume (0.5), is_submit_score, positon_gallery, is_first_game, skin_selected (2 ; game_version 12 au premier lancement), speedmeter_state, total_play_times, stat_total_distance, stat_{miki,kiri,touko,misato}_crash, achievement_cache.

## SceneGame

- Machine à états en `this+0x154` (états singletons : StatePlay, StateGameOver, la jauge (anonyme), CCStateNone…). `update(dt)` appelle l'état courant.
- Toucher : début → jauge `JumpMeterLayer::startPowerAction` (tag 0x66) si l'état est la jauge ; fin → `finishAction` et passage à l'état suivant. Pendant `StatePlay` : fin de toucher = attaque aérienne si `aerial_enabled` (offset 0x4d)…, et allume un feu d'artifice si la couche existe.
- Succès de fin de partie (`sendGameCenterMessagesImpl`), distance `param+8` : ≥1500 → 1, ≥3000 → 2, ≥7500 → 3, ≥15000 → 4, ≥42195 → 5 ; progressions 8 à 11 ; angle ≥ 89 et puissance ≥ 90 avec distance ≤ 5 → 6.
- Pause : `MSG_PAUSE_SHOW` / `MSG_PAUSE_HIDE` ; menu pause : 1 reprendre, 2 again (son se03, scène SceneAgain), 3 quitter (vers le titre, entrée 2 « glissée »), 4 mur de pubs, 5 boutique.

## StateControlDelegate (le vol)

Champs (offsets) : 4 vx, 8 vy, 0xc px, 0x10 py, 0x14 r (rotation), 0x18/0x1c angle et puissance de la jauge, 0x20 slowcount, 0x24 slowinterval, 0x28 charapos, 0x38 nolimit, 0x39 hitenabled, 0x3a nogravity, 0x3b… drapeaux setSpecial, 0x48/0x68 minuterie, 0x4c aerialenabled, 0x4d aerial actif, 0x54 jauge aérienne (0..100), 0x58 coups vers le haut restants (3), 0x5c/0x60 vitesse sauvée (vpush), 100 intervalle (1/60 ? 0x3c888889 = 0.016666668), 0x74 cffs (99 = aucun), 0x78 cffcount, 0x9c relances, 0xa4 Taichi, 0xb0 pile des personnages (deque), 0xac personnage courant.

- Départ (`initializeGameParameters`) : angle et puissance lus sur la jauge (tag 0x66 : +0x184 angle, +0x188 puissance) ; vx = cos(angle°) × puissance × 0.3, vy = sin(angle°) × puissance × 0.3, px = 0, py = 0.75, r = 0, intervalle 1/60, cffs 99, jauge aérienne 100, 3 coups vers le haut, aérien permis, Nanaka dispo (0x7e). Ancre des couches 0x170 et 0x160 à (0.3, 0). Pile des personnages : tirés au hasard parmi les enfants de la couche 400 (round(n × rand / 2³¹)).
- `setSpecial(id, on)` : 0x69 → 0x41, 0x6a → 0x3c, 0x6b → 0x3e, 0x6c → 0x3f, 0x6d → 0x3b, 0x6e → 0x3d.
- `slowWithInterval(n, si)` : slowcount = n, slowinterval = si ; `slowWithDistance(n, d)` : si = min(d / (|v| × n), intervalle).
- `setComicForceField(type)` : couleurs RVB par type : A (80,FF,80), B (FF,80,80), C (80,80,FF), D (FF,FF,80). Type C : vitesse sauvée, sans gravité, vx 10, vy 20, cffcount + 20 ; autres : cffcount + 30. Puis `Taichi::cff_start(couleur, cffcount > 0, type changé)`.
- `update_aerial_state(on, haut, dt)` : jauge += dt × 33.33 (max 100), texte « %3.0f: » (tag 0x192), à 100 couleur (66,66,FF) ; disponible si aérien : coup vers le haut si restants > 0 (mode 0), sinon jauge pleine (mode 2) ; non : 1 ou 3.
- `boost(power, angle)` : p = boost_apply_cff(power) ; vx += cos(angle°) p ; vy = |vy| + sin(angle°) p ; relances += 1 ; succès 0x1a/0x1b/0x1c à 4/6/10 relances.
- `aerial_boost` : a = atan2(vy, vx) × 0.9 (double) ; vx += 10 cos a ; vy = −(vy + 10 sin a) ; relances += 1.
- `boost_apply_cff` : type 0 (A) : cffcount −10 (≤0 → fin), puissance ×2 ; type 1 (B) si cffcount < 60 : cffcount += p × 0.2 (max 60 ?), p × 0.9.
- C.F.F. D au sol : cffcount −6, vy = √max(vy² + 19.6 py, 0) × 1.1, vx × 1.1, son se19.
- C.F.F. B : relâche si vx < 2, vy ≤ 0, py < 5, py ≤ vy² × 0.10204 (= vy²/9.8), touchable, pas de ralenti, gravité.
- C.F.F. C : au-dessus de py 2.3 (double) : vol rasant vx 55, vy 0, py 2.3 ; sinon cffcount −= vx × 0.06 × dt ; affichage « %03d ».
- `execute_impl(dt)` (une image) :
  - temps de jeu (scène +0x1ac) += dt ; C.F.F. B ou C en cours : leur traitement.
  - py = 0 et vx, vy < 1e-4 → vx = vy = 0, état fin de partie (avec px, angle, puissance).
  - vx plafonné à 128.
  - pas : sans ralenti (slowcount ≤ 0) : si nolimit, dt ; sinon lim = 1.28 si −8.2/py ≤ −1.8, sinon (−8.2/py + 2.8) × 1.28 ; pas = min(lim / max(vx, |vy| + 9.8 dt), dt). Avec ralenti : s = min(0.08 / max(vx, |vy| + 9.8 si), si) ; slowcount −= dt / intervalle ; pas = s × dt / intervalle.
  - px += pas × vx. Sans gravité : py += pas × vy. Sinon py += (vy − 4.9 pas) × pas ; vy −= 9.8 pas ; sous 0 : relances = 0 ; C.F.F. D en cours → son traitement, sinon rebond vx × 0.8, vy = √max(vy² + 19.6 py, 0) × 0.8, Taichi::bounce(vx, vy) ; py = 0, 0x3d = 0.
  - Zoom des couches 0x170 et 0x160 : py ≥ 2.5 → max(1/(0.4 py), 0.25) ; sinon retour progressif : échelle − 0.01 si > 1, sinon 1.
  - r += min(vx × 30 × pas, 30), ramené dans l'intervalle (clamp_angle).
  - Minuterie 0x68 −= dt (à 0 : 0x48 = 0). Personnages : quand px + 20 ≥ charapos : charapos += 10, le suivant de la pile entre en scène à charapos (l'ancien reçoit le tag du nouveau).
  - Puis déplacement des décors (0x160, 0x168), de Taichi, des couches 0x188 et 0x18c, et des personnages (`moveCast(px, py, r, dt)`). Un personnage en scène sorti à gauche (x ≤ −1350) ou inactif est remis à une place au hasard dans la pile (sauf Youko, tag 0x6d, quand elle bloque) ; sinon il est rendu visible.
  - Mode aérien (0x24) changé : étiquette tag 400 gris (CC,CC,CC), angle 0 ; mode 0 : (FF,66,66) angle 10 ; mode 2 : (66,66,FF) angle −10.
  - Toutes les 5 images : score « %9.2f: » (min(px, 1 000 000)) ; record (scène +0x1b0) atteint la première fois → score en rouge ; puis couche 0x194 (py, r, fin), couche 0x180, compteur de vitesse 0x17c (vx, vy) sauf s'il est masqué (« ---.--:/; »).
  - Feux d'artifice (couche 0x164 présente) : toutes les 30 images, 20 % de chances (rand ≥ 0.8).

## GameCast (les personnages croisés)

Même logique que `GameCharacter` de la version Flash, à 100 points par mètre (au lieu de 150).

- `setStagePosition(pos)` : en scène, px = pos ; zone de contact [pos − hitx − 0.5 ; pos + hitx + 0.5] (0x128, 0x12c ; hitx en 0x120), hauteur < hity + 0.5 (0x130 ; hity en 0x124) ; état 0x194 = −1.
- `moveCast(scène, px, py, r, dt)` (si actif) : x = (pos − px + décalage 0x134) × 100.
  - Visage (contact) affiché si pos − px < 30 (sauf Youko-bloc, tag 0x71).
  - Dépassé (pos − px < −1) : passé ; première fois → Nanaka dispo, ensuite Nanaka dispo si fmod(pos, 100) == 90 ; puis `passAction`.
  - Dans la zone, touchable, contact non encore fait : ralenti (1000, 0) ; combo (0x40) → motionCombo, état 2 ; sinon si Youko bloque (0x3b) et ce n'est pas le tag 0x6d → motionBlock (état 3) ; sinon `special()` : 0 → crash (motionCrash, état 0) ; spécial dispo sans « stop » (0x7d) → chrono SpecialLayer (son, tag 0x72) ; sinon …
  - Chrono : 0 raté → ng, crash ; 1 réussi → ok, son, 1 s puis motion spéciale (état 1). Avec Youko (0x41) et état 4 : variantes YoukoBlock.
  - Inactif : visible si x > −1350.
- Sons : chrono spécial se18 (arrêté au résultat), réussite se08.
- `init` : nœud 64 × 160, ancre (0.5, 0.5), hitx = hity = 0.5, décalage 0x134 = (largeur visible × 0.5 + const) × 0.01, délai de disparition 0x144 = −1.
- Animations : armatures CocoStudio (tag 999), « normal » au repos ; callbacks de fin et d'images ; sous-mouvements de Taichi par image (`SubMove`, carte image → déplacement). `on_special_frames(dt)` : round(dt / intervalle) appels de l'image spéciale (rattrapage).
- `positionTaichiBone` : os de Taichi à ((px − pos) × 100, py × 100), rotation de Taichi, couleur de Taichi.

- Vtable de StateControlDelegate : 0x14 boost(p, angle), 0x18 boost_apply_cff, 0x24 mode aérien, 0x2c cff_clear, 0x30/0x34/0x38 C.F.F. B/C/D, 0x3c slowWithInterval, 0x40 slowWithDistance, 0x44 setSpeedBlind.
- `SubMove` (carte image → mouvement) : à l'image exacte k, vitesse (x, y, rotation°) par image, plus un déplacement unique (dx, dy).
- Personnages : `special()` (spécial disponible ?), `motionCrash` (relance boost(0x110, 0x114), son), `motionCombo`, `motionSpecial`, `motionBlock`, `passAction`, `onNextChar`, `cbArmatureFrame` (« special_unpause »…), `onEnterSubFrame` : un fichier par personnage (Miki, Kiri, Misato, Touko, Sakuraba, Tomoki, Youko, YoukoBlock, Nanaca), à lire en écrivant chacun.
- Miki : tag 0x6c, boost 11 / 70°, zone hitx 0, hity 1.25, armature « miki » (os « taichi »).

### Personnages : portés dans `game/play/cast.rs`

- Vtable de GameCast (décalage d'appel = décalage de table − 8, voir `Tools/Android/vt.py`) : 0x1f8 moveCast, 0x1fc setStagePosition, 0x200 onNextChar, 0x204 passAction, 0x208 motionCrash, 0x20c motionSpecial, 0x210 motionCombo, 0x214 special, 0x218 motionBlock, 0x21c cbMotionCFF, 0x220 cbArmatureFrame, 0x224 cbArmatureEvent, 0x228 resetArmature(obj), 0x22c resetArmature(), 0x230 playAnimatioinOnce, 0x234 on_special_frames, 0x238 cbMotionSpecial, 0x23c onEnterSubFrame ; YoukoBlock : 0x240 motionDefence, 0x244 motionSpecial, 0x248 moveCast.
- Pointeurs de méthodes en @0062b544.. (virtuels : décalage, 1) : cbArmatureEvent, cbArmatureFrame, resetArmature, cbMotionCFF, cbMotionSpecial.
- CCArmatureAnimation (code) : 0x8c play, 0xa8 gotoAndPlay, 0xac gotoAndPause, 0x1c pause, 0x20 resume. CCBone 0x19c setOpacity.
- La rotation du nœud d'un os s'ajoute à son inclinaison (radians) : les « × 0.01745 » du jeu sont justes. Taichi::getRotation est celle de la couche, toujours 0 (setRotation va au sprite).
- merge*.plist nomment « merge-hd.png », absente : le jeu donne la texture (addArmatureFileInfo(image, plist, json)).
- ResourceLoader::reloadArmatures (changement de skin) : vide le cache des images et des armatures, recharge gamesheet, backgrounds, retire c_taichifly.png, puis les armatures avec la feuille du skin.

### Feux d'artifice, transitions

- FireworksLayer / Firework : portés dans `game/play/fireworks.rs`.
- CCTransitionProgressVariant (classe du jeu, exportée à part : ExportGame.java <dossier> CCTransitionProgressVariant) : barre CCProgressTimer de l'ancienne image, 100 → 0 %. AGAIN : 0.5 s, centre (0.5, 0), sens (1, 0) vers SceneAgain ; QUIT : centre (0, 0.5), sens (0, 1) vers le titre. Titre → options/galerie et retours : CrossFade 0.6.
- SceneAgain : « seeyou.png » ancré (1, 0) en (largeur − 5, 0), partie 1.2 s après, sans transition.

## Taichi (le joueur en vol)

- Sprite `SkinResource::getTaichiFlyImageName`, 3 traînées « lightsmall.png » (batch, enfant tag 2), étiquette « 0000 » arialblack32.fnt (tag 10, cachée : compteur du C.F.F. C).
- `moveCast(px, py, r)` : visible si py ≤ 14 ; y = py × 100 ; rotation r ; puis l'image du C.F.F. D ou C en cours.
- `bounce(vx, vy)` : vol1 = min(vx × 10 × 0.01, 1), vol2 = min(vy × 0.1, 1) ; se07 au volume vol1 si ≥ 0.03, se14 au volume vol2 si ≥ 0.03.
- `cff_start(couleur, b, c)` : teinte 1.5 s ; anneaux (tags 0x1e..0x20) en rotation/échelle (0.5 s 180° ×0.72 puis 90° ×0.43 ; 1 s ; 1 s), son.
- C.F.F. A : se01 ; B : charge se09, relâche se141413 ; C : se10 en boucle, traînées qui reculent de 6.6 / 13.2 / 19.8 par image (retour à 0 passé −66 / −132 / −198, y aléatoire ±50), rotation sin(n × 0.157) × 60 ; D : 40 images, échelle x = (100 + 50 sin(n × 0.0785)) × 0.01, y = (100 − 50 sin) × 0.01, enfant 5 à 0.7 / échelle.
