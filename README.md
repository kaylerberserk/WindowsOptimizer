<div align="center">

# WINDOWS OPTIMIZER

### 🚀 Quelques questions, puis Windows 11 est réglé pour vous

*Un seul fichier : il s'adapte au PC, fait tout, vérifie, et sait revenir en arrière.*

![Windows](https://img.shields.io/badge/Windows-11-0078D6?style=for-the-badge&logo=windows&logoColor=white)

</div>

Windows 11 est la seule cible prise en charge. Certaines options dépendent de la version de Windows, du matériel et des pilotes ; sur un PC professionnel ou géré par une organisation, des règles peuvent empêcher les modifications.

> Le script modifie réellement Windows. **Tout optimiser** ne réduit les protections que si vous le choisissez. Certains [autres outils](#autres-outils--a) suppriment des données. Un point de restauration ne remplace pas une sauvegarde de vos fichiers.

## 🚀 Démarrage rapide

Collez cette commande dans **PowerShell**, puis acceptez la demande d'administration :

```powershell
irm https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main/launcher.ps1 | iex
```

Le lanceur résout la révision publiée via l’API GitHub, télécharge le script de cette révision et l'ouvre dans une fenêtre administrateur. Vous pouvez aussi [télécharger All in One.cmd](https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main/All%20in%20One.cmd) et l'exécuter en tant qu'administrateur.

### Tout optimiser — [O]

Appuyez sur **[O]**, puis choisissez votre usage en **2 écrans**. Le conseil en vert tient compte de votre PC et pré-remplit des réglages par défaut sûrs (extras conservés, protections normales, animations coupées uniquement si `<= 8 Go` de RAM). Vous gardez la main sur chaque ligne depuis l'écran récapitulatif.

| Écran | Choix |
|---|---|
| **1. À quoi sert surtout ce PC ?** | **[A]** Jeux en mode Performance · **[B]** Jeux en mode Équilibré · **[C]** Internet, films et bureautique · **[D]** Montage vidéo et création 3D |
| **2. Avant de lancer** *(récapitulatif)* | **[O]** Lancer l'optimisation · **[M]** Retour au menu · ou modifier une ligne : **[U]** usage, **[I]** IA et applications, **[F]** fenêtres, **[S]** sécurité *(sauf Internet)*, **[V]** Valorant *(si détecté)*, **[N]** pilote du SSD NVMe *(si présent)* |

**Personnalisation optionnelle depuis l'écran 2 :**

- **[I] IA et applications** : **[A]** IA, widgets et applications indiquées · **[B]** IA uniquement · **[C]** Ne rien retirer *(par défaut)*. Avec **A ou B**, les captures de Recall seront effacées définitivement.
- **[F] Fenêtres** : **[A]** Avec animations et transparence · **[B]** Sans ces effets *(par défaut si `<= 8 Go` de RAM)*.
- **[S] Sécurité** *(sauf usage Internet)* : **[A]** Ne rien changer *(par défaut)* · **[B]** Les réduire en gardant l'antivirus · **[C]** Les réduire et couper Defender.
- **[V] Valorant** *(si Jeux et jeu détecté)* : garder vos graphismes *(par défaut)* ou passer en plein écran avec la qualité minimale.
- **[O]** lance l’optimisation. Enregistrez votre travail avant de confirmer. La connexion Internet peut être interrompue brièvement.

Le script tente de créer un point de restauration ou reprend le sien s’il date de moins de 24 heures. Il nettoie les fichiers temporaires et les anciens réglages, configure Windows et les pilotes, puis installe les composants Visual C++ et DirectX manquants. Il enregistre vos réponses.

L'écran final résume ce qui a été fait : place libérée, anciens réglages remis à niveau, nombre de réglages contrôlés, point de restauration, vos choix, et ce qu'il reste à vérifier. Il propose ensuite de redémarrer.

La fois suivante, **[O]** affiche directement vos choix enregistrés. Un deuxième **[O]** les applique.

<details>
<summary>D'où vient le conseil</summary>

Le script regarde seulement si le PC est portable ou fixe, sa carte graphique, sa mémoire et si des plateformes de jeu (Steam, Epic Games, Riot, Battle.net, EA, Ubisoft, GOG, Roblox) ou des logiciels de création (Premiere, After Effects, DaVinci Resolve, Blender, 3ds Max) sont installés. Rien n'est envoyé. La raison du conseil est affichée sous les réponses.

</details>

<details>
<summary>Ce que retirent les réponses A et B sur les extras</summary>

- **A et B** : Copilot (dont l'application et l'aide du Bloc-notes), l'IA d'Edge et de Chrome, et Recall. **Les captures d'écran déjà prises par Recall sont effacées, sans retour possible.**
- **A seulement** : les Widgets et les applications Actualités, Solitaire, Hub de commentaires, Astuces, Skype, Forfaits mobiles, Réalité mixte, Contacts et les jeux King, si elles sont présentes, pour votre compte. Edge et Chrome s'arrêtent vraiment quand vous les fermez : plus de notifications ensuite.
- Repasser à **C** remet Copilot, les Widgets et l'IA des navigateurs. Les applications se réinstallent depuis le Microsoft Store. Recall se réactive dans [Réglages rapides](#reglages--r).

</details>

<details>
<summary>Ce que le nettoyage automatique efface, et ce qu'il garde</summary>

Il efface les fichiers temporaires de Windows et de votre compte, les journaux (CBS, DISM, OneDrive, Defender) et caches d'applications qui datent d'avant le dernier démarrage et de plus d'un jour, les rapports de plantage et vidages mémoire de plus de 30 jours, les téléchargements Windows Update de plus de 7 jours (hors redémarrage en attente) et le cache d'optimisation de livraison. Il ne touche ni à la corbeille, ni à `Windows.old`, ni à vos dossiers. Le nettoyage complet reste dans [Nettoyage et outils](#autres-outils--a).

</details>

<a id="vérifier-mon-pc--v"></a>

### Vérifier ou annuler — [V]

Après une mise à jour de Windows, ouvrez cet écran : il dit si le PC est en ordre et propose une seule action conseillée. L’analyse ne modifie aucun réglage. Si une partie du PC est illisible, le script le signale.

<details>
<summary>Le pilote NVMe natif : ce qu'il change, et comment revenir</summary>

Windows 11 contient un pilote plus direct pour les SSD NVMe, prévu à l'origine pour Windows Server 2025. **Tout optimiser** le demande pour tous les usages sauf Internet, si le PC a un SSD NVMe piloté par Microsoft, une version de Windows qui contient ce pilote et que **BitLocker est inactif** sur le disque système (si BitLocker est actif, le basculement automatique est refusé pour éviter une demande de clé de récupération au démarrage). Il s'active au redémarrage.

- Microsoft ne l'active pas lui-même sur Windows 11 et peut le bloquer par une mise à jour. Windows garde alors le pilote standard. Le rapport technique (**[V] → [D] → [C]**) indique le pilote réellement utilisé.
- Certains logiciels de SSD, comme Samsung Magician, peuvent ne plus reconnaître le disque.
- Pour revenir au pilote standard : **[N]** sur l'écran **Avant de lancer**, ou **[R] → [N]**, puis redémarrez.

</details>

| Touche | Effet |
|---|---|
| **[C] Tout corriger** | Remet ce qui a changé depuis votre dernière optimisation et retire les restes d'anciennes versions du script. |
| **[A] Revenir en arrière** | Propose de revenir au dernier point de restauration disponible du script. Vos documents ne changent pas ; les programmes installés depuis sont retirés. Vous pouvez aussi choisir une autre date. |
| **[O] Tout optimiser** | Remplace **[C]** quand le PC n'a jamais été optimisé ou que le script a évolué depuis. |
| **[D] Autres options** | **[A]** annule la dernière correction. **[B]** pose quelques questions sur les réglages inhabituels de Windows. **[C]** crée un rapport technique pour la personne qui vous aide. |

<details>
<summary>Ce qui est vérifié, limites et sauvegarde</summary>

**Revenir en arrière** indique avant confirmation si vos réglages personnels peuvent être repris. Si la copie manque, est illisible ou appartient à un autre compte, seul le retour Windows est proposé. Les anciennes copies restent dans `Backups`, même si Windows ne liste plus leur point. Pour les copies créées sans confirmation de lecture des options de démarrage, le script laisse ces options en place.

- **Restes** : ce que les anciennes versions écrivaient et que le script n'utilise plus, avec la valeur exacte (registre, tâches, services, réseau, énergie des appareils, pare-feu et Defender), et les protections qu'elles avaient affaiblies.
- **Vos réglages** : chaque valeur est comparée à celle relevée après **Tout optimiser**. Un écart peut être votre propre choix. Les fichiers, les tâches planifiées, les options de démarrage et le profil NVIDIA ne sont pas comparés.
- **Annuler** : **[D] → [A]** annule la dernière correction, puis propose en une question de remettre l'état d'origine des services, du mode d'alimentation, de `DisableCoInstallers`, des affinités IRQ, de la veille USB/HID et des réglages de jeu. En cas de conflit, la sauvegarde reste disponible.
- **Réglages inhabituels** : certaines valeurs peuvent venir d'un autre outil, d'une ancienne version ou de vous. **Tout corriger** n'y touche pas et l'écran principal n'en parle pas. **[D] → [B]** les regroupe par thème (jeux en plein écran, connexion Internet, souris et clavier...). Entrée ne change rien ; **[O]** remet tout le thème comme Windows, après sauvegarde.
- **Rapport technique** : **[D] → [C]** écrit `%ProgramData%\WindowsOptimizer\Rapport.txt` et l'ouvre. Il contient chaque valeur trouvée, le pilote du disque Windows, le profil NVIDIA (et un pilote changé depuis son application) et un diagnostic en lecture seule : Audio HD PCI hors mode MSI, affinités IRQ, `GameInput`, mémoire jusqu’à 8 Gio, événements TDR/WHEA/Kernel-Power 41, plantages répétés sur 7 jours et priorités en arrière-plan.
- **Une ancienne préférence n'est remise qu'une fois.** Si elle revient, elle reste en place : seul **[D] → [B]** la propose encore.
- **Plusieurs comptes** : lancez **Tout optimiser** une fois depuis chaque session. Avec le mot de passe d'un autre compte, ce sont les préférences de cet autre compte qui changent ; le script le signale.
- **Restent en place** : la mise à l'échelle de l'écran, le verrouillage numérique, le démarrage rapide, l'hyperviseur et les réglages qu'un outil comme MSI Afterburner peut écrire. Les options de démarrage, les profils NVIDIA et les plans d'alimentation en double sont signalés dans le rapport, jamais modifiés ici.
- **Choix conservés**. Les profils et la correction automatique laissent en place les files souris et clavier, `FastSendDatagramThreshold` et `ASPMOptOut`. Leur présence ne prouve aucun gain.
- **PC d'entreprise ou d'école** : les réglages imposés par l'organisation, ou par une stratégie de groupe locale, ne sont ni signalés ni corrigés.
- **Suppression à la demande**. **[V] → [D] → [B]** propose aussi `CpuPriorityClass` de `MsMpEng.exe` (1), `TcpAckFrequency` (1), `TcpDelAckTicks` (0) et `TCPNoDelay` (1), dans les thèmes Antivirus et Connexion Internet. Le rapport donne le chemin exact de chaque valeur. Les autres types et données restent en place.
- La sauvegarde est écrite avant toute correction sous `HKLM\SOFTWARE\WindowsOptimizer\Recuperation`, par compte, puis chaque valeur est relue.

</details>

### Installation des runtimes

<details>
<summary>Installation automatique, contrôles et journaux</summary>

**Tout optimiser** installe les composants manquants en arrière-plan pendant les premières étapes, puis attend leur fin avant de régler le réseau. Si ce lancement échoue, il reprend au premier plan. Les signatures Microsoft et l'installation restent contrôlées ; les échecs sont détaillés dans `%ProgramData%\WindowsOptimizer\Journal.txt`, le journal de la dernière optimisation et des outils lancés depuis.

Visual C++ est considéré présent à partir de 14.40 pour chaque architecture ; DirectX June 2010 exige toutes ses DLL. Sinon, l'installateur officiel est lancé.

</details>

## 🛠️ Profils et fonctionnalités

### Les quatre usages

| Réponse | Réglages | Énergie |
|---|---|---|
| **Jeux / Performance** | Jeu et latence : carte graphique, clavier, souris, réseau | Performance Max : plus de bruit, de chaleur et de consommation |
| **Jeux / Équilibré** | Les mêmes | Éco : plan Équilibré et économies d'énergie |
| **Internet, films, bureautique** | Quotidien : sans les réglages propres aux jeux | Éco |
| **Montage vidéo, 3D, création** | Quotidien | Performance Max |

Changer de réponse annule seulement les réglages propres à l'ancien usage : Windows n'est pas remis à zéro.

### Effets à connaître dans les profils

- **Tous les profils** : moins de suggestions, d'historique (Explorateur, recherche) et de diagnostics Edge ; le son ne baisse plus pendant les appels. La recherche Windows reste disponible. Quotidien et Eco ne les rétablissent pas tous.
- **Navigateurs** : l'accélération matérielle, QUIC et le DNS sécurisé automatique restent gérés nativement par Edge et Chrome (vous pouvez par exemple couper l'accélération graphique pour partager un flux protégé). Les réglages de préchargement, d'onglets en veille, d'économiseur d'énergie et d'arrière-plan passent par le canal recommandé (`\Recommended`) : la valeur conseillée est proposée sans bloquer vos paramètres.
- **Portable en Quotidien + Eco** : le journal de batterie et la page Alimentation et batterie des Paramètres restent fonctionnels. Aucun profil ne modifie l'hibernation ni le démarrage rapide.
- **Quotidien + Eco** : le mode d'alimentation Windows est remis sur Équilibré (les surcharges « Performances maximales » sont retirées ; l'ancien mode est sauvegardé pour restauration via **[V] → [D] → [A]**), le Wi-Fi reste en économie d'énergie sur batterie (0 sur secteur, 2 sur batterie). Sur portable, le lissage TCP (pacing) est activé.
- **Réseau, Performance Max** : économies d'énergie de la carte réseau réduites, selon ce que propose le pilote ; avec Jeu, regroupement des paquets (RSC, LSO) coupé en plus.
- **La partie Internet** demande la désactivation d’ECN pour TCP. Performance Max peut déplacer la base RSS hors du premier cœur physique si Windows décrit clairement les cœurs, que deux restent disponibles et que les bases sont libres. Le paramètre Realtek `IntMitiInterval` reste intact. Éco restaure les valeurs sauvegardées pour le délai de connexion TCP, le nombre de retransmissions, les algorithmes de congestion et la répartition RSS par carte. Sans sauvegarde, ces réglages restent en place.
- **Jeu** demande la fréquence de rafraîchissement variable (VRR) pour les jeux et écrans compatibles, active le mode MSI sur les contrôleurs PCI Audio HD (`HDAudBus`) et, sur PC fixe, demande la désactivation de la veille sélective / D3 des périphériques d'entrée USB/HID en Performance Max (sauvegardée et rétablie en Éco, hors Jeu ou via **[V] → [D] → [A]**) et (`>= 4` processeurs logiques) tente de séparer l'affinité IRQ du contrôleur USB de la souris et des cartes réseau PCI dont le RSS est désactivé ou limité à une file, hors du cœur du CPU 0 sans écraser une affinité personnalisée existante (état antérieur sauvegardé et rétabli en Quotidien ou via **[V] → [D] → [A]**). Si Windows distingue des classes de priorité matérielle et que deux autres cœurs restent disponibles, le script réserve la classe la plus élevée. Il privilégie alors pour la souris la meilleure classe restante. La répartition tient compte des threads du même cœur et, sur un processeur à plusieurs blocs de cache (Ryzen à deux CCD), reste dans le bloc du CPU 0. Si le statut RSS est inconnu, le script ne fixe pas l’affinité réseau. Les profils préservent la mise à l’échelle de l’affichage. **[V] → [D] → [A]** montre le masque configuré du contrôleur et la base RSS rapportée par la carte. Ces indications ne mesurent pas le processeur qui traite chaque interruption. Une ancienne sauvegarde IRQ sans masque appliqué vérifiable demande un contrôle manuel. Quotidien restaure les trois préférences DirectX sauvegardées par Jeu et conserve les autres options.
- **Jeu, réglages adaptés au PC**. L'état d'origine est sauvegardé, puis remis en Quotidien ou via **[V] → [D] → [A]**. Une valeur modifiée entre-temps par vous ou un autre outil reste en place. Ces choix viennent de l'auteur ; aucun gain n'est mesuré.

  | Réglage | Quand |
  |---|---|
  | Priorité haute de `csrss.exe` (souris, clavier, fenêtres) | Jeu + Performance Max |
  | Options plein écran de GameDVR à `0` | Jeu |
  | Nouvelle compression NTFS coupée | Jeu, sauf Windows compacté ou disque système de moins de 128 Gio |
  | Priorité réseau de Fortnite (DSCP 46, TCP et UDP) | Jeu, après redémarrage, sauf règle Fortnite déjà active ou PC géré par une organisation |
  | Regroupement des interruptions Realtek (`InterruptModerationLevel=1`) | Jeu + Performance Max, si le pilote installé connaît ce réglage |
- **Mémoire**. Tous les profils activent la compression et la fusion de pages jusqu’à 8 Gio inclus et permettent la pagination du noyau (`DisablePagingExecutive=0`). Au-delà, ils désactivent les deux options et demandent `DisablePagingExecutive=1`. Le script utilise la capacité installée, à défaut la mémoire visible. Si aucune mesure n’est disponible, il conserve ces trois réglages et signale l’erreur. Ce seuil est un choix de profil. Surveillez la pagination sous charge.
- **Performance Max** : économies d'énergie des disques coupées (Eco les rétablit).
- **Defender** n'est modifié par **Tout optimiser** que si vous réduisez les protections : analyses allégées avec **[B]**, arrêt avec **[C]**. Revenir à **[A]** remet tout. Si Windows protège Defender, le script allège ses analyses et vous le signale. **[R] → [D]** permet d'alléger ses analyses (5 % du processeur visés, priorité basse, sans analyse hebdomadaire, fichiers réseau et amovibles ignorés), de le couper ou de tout remettre.
- Defender peut signaler les modifications du fichier **hosts**. Le script ne crée plus d’exclusion automatique. **[R] → [H] → [D]** supprime après confirmation toute exclusion de ce chemin exact, y compris une exclusion personnelle. **[R] → [H] → [C]** retire uniquement le bloc de télémétrie délimité par `# Telemetry Block Start` / `# Telemetry Block End`, en conservant vos autres entrées.
- **Menu contextuel** : ajoute « Devenir Propriétaire » aux fichiers et dossiers (prise de possession `takeown`/`icacls`) ; **[R] → [K] → [A]** restaure l'état capturé.

<a id="reglages--r"></a>

### Réglages rapides — [R]

**Tout optimiser** s'occupe déjà de tout. Cet écran sert à revenir sur une seule chose. Il montre l'état actuel (**ACTIF** ou **COUPÉ**) et la même lettre fait l'inverse.

| Touche | Réglage | Effet |
|---|---|---|
| **[I]** | IA, Edge et Widgets | Ouvre le sous-menu dédié : **[C]** Copilot, **[G]** IA d'Edge et de Chrome, **[L]** Recall, **[W]** Widgets, et **[T]** Tout couper / Tout remettre. Couper Recall efface ses captures. |
| **[B]** | Animations | Les coupe ou les remet. |
| **[P]** | Énergie | Bascule entre Éco et Performance Max, sans changer d'usage. |
| **[N]** | Vitesse du disque SSD | Mode rapide (pilote NVMe natif) ou mode normal (pilote standard). Visible seulement si le PC est concerné. |
| **[D]** | Antivirus Defender | Protection complète, analyses allégées ou arrêt. |
| **[K]** | Protections du processeur | Voir [ci-dessous](#protections-du-processeur). |
| **[U]** | Confirmations UAC | Coupe ou remet les demandes d'autorisation. |
| **[F]** | Confidentialité, navigateurs | Applique ces réglages seuls, ou les remet comme avant. |
| **[V]** | Graphismes de Valorant | Applique le profil fourni ou remet les anciens fichiers, jeu fermé. |
| **[H]** | Réparer d'anciens réglages | Store, famille et synchronisation bloqués par une ancienne version, réglages d'Edge, fichier `hosts`. |

<a id="autres-outils--a"></a>

### Nettoyage et outils — [A]

Ce que **Tout optimiser** ne fait pas sans vous le demander. Le résultat tient en une phrase ; le détail est dans `%ProgramData%\WindowsOptimizer\Journal.txt`. Toutes les touches sont des lettres : pas de touche Maj sur un clavier AZERTY.

| Touche | Outil | Effet |
|---|---|---|
| **[N]** | Nettoyer en profondeur | Vide aussi les caches, les journaux et la corbeille. Garde les petits rapports d'écran bleu des 30 derniers jours, utiles en cas de panne. S'il existe, `Windows.old` fait l'objet d'une question avant de commencer. |
| **[A]** | Désinstaller des applis | Copilot, Clipchamp, Teams, Outlook, Solitaire, Actualités, ou un lot pour tous les comptes. |
| **[O]** | OneDrive | Le désinstalle. Le dossier local est supprimé, sauf si Bureau, Documents ou Images y sont rangés. |
| **[E]** | Microsoft Edge | Le désinstalle en gardant WebView2. Certaines fonctions de Windows peuvent être affectées. |
| **[R]** | Point de restauration | En crée un tout de suite. |
| **[S]** | Refaire une seule partie | Windows, mémoire, disques, carte graphique, Internet, clavier et souris, Visual C++ et DirectX. |
| **[X]** **[T]** | MAS, WinUtil | Programmes externes, sous votre responsabilité. |

<details>
<summary>Confidentialité et navigateurs : effets, sauvegarde et limites</summary>

**Tout optimiser** applique la confidentialité pour tous, et l'arrêt des navigateurs si vous retirez tous les extras.

| Choix | Effet et limite |
|---|---|
| Confidentialité | Diagnostics facultatifs, identifiant publicitaire, personnalisation, suggestions et highlights de recherche réduits. `AllowTelemetry=1` sur Home/Pro et `0` sur Enterprise/Education ; un `0` préexistant est conservé. Edge `DiagnosticData=0` et `PersonalizationReportingEnabled=0`, Chrome `MetricsReportingEnabled=0`. Publicités Edge coupées : recommandations, Spotlight, invites navigateur par défaut et bouton Acrobat. Shopping, Rewards et le contenu du nouvel onglet sont préservés. Sites suggérés retirés du menu Démarrer (Pro et plus). Cela ne prouve pas l'absence de toute collecte. |
| Navigateurs | Edge : démarrage rapide et arrière-plan coupés, préchargements limités. Chrome : mode arrière-plan coupé. L'ouverture suivante peut être plus lente. WebView2 reste disponible pour les applications. |

Certains réglages valent pour **tous les comptes** du PC. Les autres visent le compte affiché : si Windows a demandé le mot de passe d'un autre administrateur, c'est son profil qui change.

Chaque valeur est sauvegardée à sa première application dans `%ProgramData%\WindowsOptimizer\Backups\recommended-<SID>.json`. **[R] → [F] → [R]** la remet. La sauvegarde est conservée ensuite ; si elle est absente ou illisible, rien n'est restauré. Sur un PC déjà modifié par une ancienne version, elle contient cet état modifié. **[R] → [H] → [B]** remet seulement Shopping, Rewards et le nouvel onglet d'Edge.

La relecture du registre prouve l'écriture, pas la prise en compte par chaque programme. Vérifiez aussi `edge://policy` et `chrome://policy`.

</details>

### Protections du processeur

Ce réglage est indépendant de l'énergie. Gardez **Normales** pour un usage courant. Dans **Tout optimiser**, réduire les protections applique **Réduites pour jouer**.

| Mode | Effet |
|---|---|
| **[A] Normales** | Rétablit les réglages de sécurité capturés au premier changement, ou les valeurs d'un Windows neuf si rien n'a été capturé. |
| **[B] Réduites pour jouer** | Active VBS et l'intégrité de la mémoire (HVCI), mais réduit d'autres protections. |
| **[C] Presque toutes coupées** | Désactive VBS, HVCI et d'autres protections. Déconseillé. |

- Certains jeux et anti-cheats exigent VBS/HVCI, TPM ou Secure Boot. Les règles d'entreprise peuvent aussi bloquer certains changements.
- La protection LSA reste active (à partir de Windows 11 22H2). Si un ancien réglage l'a verrouillée dans l'UEFI, seule une procédure Microsoft depuis la récupération peut retirer ce verrou.
- L'UAC se règle à part.

## ❓ Questions fréquentes

Cliquez sur une question pour afficher sa réponse.

<details>
<summary><strong>Quel gain de FPS attendre ?</strong></summary>

Le résultat dépend du matériel, des pilotes, des logiciels et de la charge. Aucun gain de FPS n'est garanti : comparez vos jeux avant et après avec les mêmes réglages.

</details>

<details>
<summary><strong>Est-ce sans risque pour mon PC ?</strong></summary>

Des incompatibilités sont possibles après des changements de services, de réseau ou de sécurité. Si un point de restauration est disponible, **[V] → [A]** permet d’y revenir. **[A] → [S]** applique une seule partie.

</details>

<details>
<summary><strong>Est-ce compatible avec Valorant, FACEIT et les autres anti-cheats ?</strong></summary>

La compatibilité dépend du jeu et des exigences de son anti-cheat. **Tout optimiser** ne change les protections du processeur que si vous le choisissez. Le mode « Réduites pour jouer » active VBS et l'intégrité de la mémoire ; « Presque toutes coupées » les désactive et peut empêcher certains jeux de démarrer. Aucun mode ne garantit la compatibilité avec tous les jeux.

</details>

<details>
<summary><strong>Puis-je relancer le script ou changer de profil ?</strong></summary>

Oui, mais cela réapplique aussi les [outils automatiques](#outils-automatiques) et ne restaure pas les fichiers ou applications supprimés. Voir les limites du [retour arrière](#retour-arrière).

</details>

<details>
<summary><strong>Dois-je redémarrer ?</strong></summary>

Un redémarrage est recommandé après un parcours complet et nécessaire quand le script, Windows ou un installateur le demande. Certains changements ne prennent effet qu'après le redémarrage.

</details>

<details>
<summary><strong>Le nettoyage supprime-t-il mes documents ?</strong></summary>

Non. Celui de **Tout optimiser** n'efface que d'anciens fichiers temporaires, journaux et caches. Le nettoyage en profondeur, **[A] → [N]**, vide en plus la corbeille, des caches et des fichiers de diagnostic. La suppression de `Windows.old`, proposée séparément, peut effacer d'anciennes données et retire la possibilité de revenir à la précédente installation de Windows par ce dossier.

</details>

<details>
<summary><strong>Quelles applications sont supprimées ?</strong></summary>

**Tout optimiser** ne retire que les applications citées [plus haut](#tout-optimiser--o), et seulement si vous choisissez de tout retirer. **[A] → [A]** propose séparément Copilot, Clipchamp, Teams, le nouvel Outlook, Solitaire et Actualités pour le compte affiché, ou un lot pour tous les comptes avec confirmation. Edge et OneDrive ont leurs options séparées ; Windows Update, Store et WebView2 sont conservés. Une désinstallation peut perdre des données locales : réinstaller depuis le Store ne les récupère pas.

</details>

<a id="outils-automatiques"></a>

<details>
<summary><strong>Quels outils se lancent automatiquement ?</strong></summary>

- **Jeu + Performance Max** applique les réglages du profil NVIDIA (notamment le mode de gestion de l'alimentation **Performances maximales**) sans remplacer les personnalisations détectées, puis vérifie la gestion d'alimentation en relisant le profil global. Le mode faible latence **Ultra**, le forçage global **VSync Off** et la qualité de filtrage de texture **Haute performance** ont été retirés (aucun gain mesuré ou risque de dégradation VRR/G-SYNC et qualité). Jeu + Éco laisse le profil en place. Quotidien demande le retour aux valeurs du pilote pour les réglages enregistrés par cette version qui figurent toujours dans le profil fourni et sont restés inchangés.
- **Récupération NVIDIA**. Les versions antérieures ne conservaient pas la liste des modifications effectuées. Dans NVIDIA Profile Inspector, exportez vos profils avant de modifier le profil de base. Vérifiez notamment G-SYNC, VRR, rBAR, DLSS, la limite de fréquence et la mémoire CUDA. Rétablissez individuellement les valeurs du pilote que vous reconnaissez. Les 26 entrées retirées du fichier ne sont pas effacées automatiquement.
- **Navigateurs**. L'accélération matérielle, QUIC et le DNS sécurisé ne sont plus forcés par stratégie obligatoire (leurs boutons restent modifiables sauf si une autre stratégie ou extension les contrôle). La section système suggère le préchargement Edge et Chrome via `\Recommended` en l’absence de stratégie. Sur un PC fixe, Quotidien + Performance Max suggère via `\Recommended` la désactivation des onglets en veille (Edge), de l'économiseur de mémoire (Chrome) et de l’économiseur d’énergie, tout en laissant chaque bouton modifiable dans les paramètres du navigateur. Les autres profils retirent ces valeurs recommandées si elles sont encore inchangées. **[R] → [F]** utilise aussi `\Recommended` pour limiter le démarrage rapide et l'arrière-plan sans griser les réglages.
- **Valorant** ne change que si vous le demandez, dans **Tout optimiser** ou avec **[R] → [V]**, jeu fermé : tous les comptes Valorant du profil Windows élevé reçoivent plein écran, qualité minimale et VSync/HDR coupés. Résolution et clés non ciblées sont conservées. La restauration remplace les fichiers entiers par leur première sauvegarde `.winopt-backup`, écrasant les modifications ultérieures.
- **Performance Max** mesure et lance SetTimerResolution immédiatement, même avec « Tout optimiser ». Le test balaie jusqu’à 51 valeurs de 0,500 à 0,550 ms par pas de 0,001 ms, affine la recherche autour du seuil où les réveils tardifs diminuent et vérifie le résultat. Un PC dont le minimum matériel est plus élevé est testé à ce minimum, jusqu’à 1,000 ms.
- **Si un autre programme limite le test ou si les résultats fluctuent**, une valeur mesurée reste active. Le calibrage reprend automatiquement à la prochaine connexion, aussi après « Tout optimiser » ou un changement qui nécessite un redémarrage. Un résultat confirmé remplace le calibrage au démarrage par un lancement direct. En cas d’erreur technique, le script conserve la dernière mesure valide et signale tout échec de lancement. Ce test ne mesure ni les FPS ni la latence en jeu.
- **Éco** arrête SetTimerResolution et retire le raccourci ainsi que les fichiers de calibrage.
- Le profil O&O ShutUp10 (`Tools/`), GoInterruptPolicy, MeasureSleep et les modèles de `Game Configs/` sont fournis dans le dépôt mais ne sont ni exécutés ni appliqués automatiquement.

</details>

<a id="retour-arrière"></a>

<details>
<summary><strong>Puis-je revenir en arrière ?</strong></summary>

**[V] → [A]** remet Windows, les pilotes et les programmes à la date du dernier point créé par le script. Les réglages du compte utilisé (apparence, souris, confidentialité) reviennent aussi, si le point a été créé par une version récente du script ; ceux des autres comptes ne changent pas. **[V] → [D] → [A]** annule seulement la dernière correction, et **[R] → [F] → [R]** seulement la confidentialité et les navigateurs. Les fichiers supprimés et les données perdues lors d'une désinstallation exigent une sauvegarde.

Pour le menu « Devenir Propriétaire », une capture ancienne ou altérée dont la provenance ne peut pas être vérifiée est conservée, mais bloque tout nouvel ajout et toute restauration automatique de ce menu. Le mode Normales peut reprendre le nettoyage interrompu d’une restauration déjà vérifiée.

</details>

<details>
<summary><strong>Puis-je réinstaller OneDrive ou Edge ?</strong></summary>

Oui, depuis Microsoft. Les politiques de mise à jour posées lors de la suppression d'Edge peuvent devoir être retirées avant sa réinstallation. Réinstaller ne récupère pas les données supprimées.

</details>

<details>
<summary><strong>Pourquoi la commande de lancement ne fonctionne-t-elle pas ?</strong></summary>

Exécutez-la dans PowerShell, pas dans l'invite de commandes. Vérifiez la connexion Internet, acceptez la demande d'administration et consultez le message d'erreur. Vous pouvez aussi télécharger le script et le lancer en tant qu'administrateur.

Pour vérifier uniquement le téléchargement depuis une copie de `launcher.ps1`, utilisez `powershell -NoProfile -ExecutionPolicy Bypass -File .\launcher.ps1 -VerifyOnly` dans PowerShell. Ce mode ne lance pas l'optimiseur et affiche la source ainsi qu'un SHA-256 informatif. Le lanceur utilise toujours le script publié, même si un `All in One.cmd` se trouve à côté de lui.

</details>

<details>
<summary><strong>Pourquoi mon antivirus affiche-t-il une alerte ?</strong></summary>

Les commandes d'administration et les modifications de sécurité peuvent déclencher une alerte. Ne supposez pas qu'il s'agit d'un faux positif : examinez le code et les fichiers téléchargés avant de poursuivre.

</details>

---

<div align="center">

**Développé avec passion par Kayler**

[**📥 Télécharger All in One.cmd**](https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main/All%20in%20One.cmd)

Contribuer ou travailler avec un agent : voir [AGENTS.md](AGENTS.md).

</div>
