# Outils d'étude de NANACA†CRASH!!

Les outils qui ont servi à étudier les deux versions originales de NANACA†CRASH!! (Flash 1.10 et Android 1.2.0) pour les portages. Tous lisent le SWF, l'APK ou la bibliothèque du jeu sans rien exécuter.

## Organisation

```
nanaca-crash\
  <fichier>.swf        le SWF original (sous n'importe quel nom ; ignoré par git)
  <fichier>.apk        l'APK original (sous n'importe quel nom ; ignoré par git)
  Nanaca-Crash-Flash\  le portage de la version Flash
  Nanaca-Crash-Android\ le portage de la version Android
  decompiled\          le code des originaux (ignoré par git)
    Flash\scripts\     l'ActionScript 2 du SWF
    Android\cpp\       le pseudo-C des classes du jeu, un fichier par classe
    Android\assets\    les fichiers texte de l'APK (Lua, XML, animations, feuilles d'images, polices)
  Tools\               ces outils
    Flash\             outils de la version Flash
    Android\           outils de la version Android
    work\              fichiers de travail (ignoré par git) : bibliothèque sortie
                       de l'APK, projet Ghidra, polices téléchargées
```

En debug, les portages cherchent aussi le fichier original à la racine du dépôt.

## Décompiler la version Flash

```
Tools\Flash\decompile.bat <chemin de ffdec-cli.jar>
```

FFDec (JPEXS Free Flash Decompiler) exporte l'ActionScript 2 du SWF dans `decompiled\Flash\scripts`. Il faut Java (JAVA_HOME, sinon celui du PATH).

## Décompiler la version Android

```
Tools\Android\decompile.bat <dossier de Ghidra>
```

1. `extract.ps1` sort de l'APK la bibliothèque du jeu, `libcocos2dlua.so` (armeabi-v7a), dans `work\android`, et ses fichiers texte dans `decompiled\Android\assets`.
2. Ghidra (en mode sans fenêtre) importe et analyse la bibliothèque, puis `ExportGame.java` écrit le pseudo-C des classes du jeu dans `decompiled\Android\cpp`, un fichier par classe. Les bibliothèques (Cocos2d-x, Box2D, Lua, la bibliothèque standard, la boutique) sont laissées de côté. Le projet Ghidra déjà analysé (`work\android\nanaca.rep`) est repris s'il existe.

Il faut Ghidra et Java (JAVA_HOME ou celui configuré pour Ghidra).

Les adresses que donnent Ghidra et les scripts Python sont celles de Ghidra, qui charge la bibliothèque à `0x10000`. Ce qu'on a lu dans le code est décrit dans `docs/android.md`.

## Scripts Ghidra

| Script | Rôle |
|---|---|
| `Android\ExportGame.java` | exporte les fonctions des classes du jeu, un fichier par classe ; avec un second argument (noms séparés par des virgules), seulement ces classes. Il passe les fonctions à la convention `softfp` d'armeabi-v7a, ajoute `this` aux méthodes, et écrit en commentaire les chaînes et les constantes que lit le code |
| `Android\DecompileAt.java` | décompile les fonctions à des adresses données, ou d'après leur nom (`Classe::methode`), y compris celles du moteur |
| `Android\Disasm.java` | affiche les instructions d'une plage d'adresses |

## Scripts Python

À lancer avec `python -I` (chaque script donne son usage en tête de fichier).

| Script | Rôle |
|---|---|
| `crc32.py` | CRC32 d'un fichier (le SWF attendu : `53A65665` ; l'APK : `BCBAB1C3`) |
| `Flash\swf_info.py` | résumé d'un SWF : en-tête (version, taille de la scène, images par seconde, nombre d'images), version d'ActionScript, nombre de balises de chaque sorte |
| `Android\elf_symbols.py` | les symboles dynamiques de la bibliothèque (nom, adresse, taille), filtrés par un motif |
| `Android\f.py` | les mots de la bibliothèque à des adresses : entier, flottant, double |
| `Android\s.py` | les chaînes chargées par adresse relative (`DAT:décalage` : la chaîne en mot(DAT) + décalage) |
| `Android\read_table.py` | un tableau de chaînes, depuis l'entrée de GOT qui pointe vers lui |
| `Android\sym.py` | des mots de la bibliothèque et le symbole vers lequel chacun pointe (pointeurs de fonctions membres) |
| `Android\vt.py` | une table virtuelle, depuis l'entrée de GOT qui pointe vers elle ou depuis son symbole : chaque décalage avec sa fonction |
| `Android\apkgrep.py` | les fichiers texte de l'APK qui contiennent des noms donnés |
| `Android\apkmeta.py` | la fin (les métadonnées) d'un fichier texte de l'APK, et les fichiers dont le nom contient un motif |
| `Android\armbox.py` | les rectangles des os d'une armature (fichier `.ExportJson`) à la première image du premier mouvement |
| `Android\fonts.py` | prépare les polices du portage Android dans `Nanaca-Crash-Android/fonts` : Roboto, Droid Sans Mono, et Noto Sans JP et TC réduites aux caractères des textes du jeu (il faut fontTools ; les polices sont à télécharger d'abord dans `work\fonts`, voir le script) |

## Autres

| Script | Rôle |
|---|---|
| `Android\sheet.ps1` | planche-contact : des captures numérotées du portage, réduites et rangées en grille avec leur numéro |
