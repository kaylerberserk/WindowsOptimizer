<div align="center">

# WINDOWS OPTIMIZER

### 🚀 Optimisation modulaire pour Windows 11

*Des profils de performance et des outils de maintenance dans un script portable.*

![Windows](https://img.shields.io/badge/Windows-11-0078D6?style=for-the-badge&logo=windows&logoColor=white)

</div>

Windows 11 est la seule cible prise en charge. Certaines options dépendent de la version de Windows, du matériel et des pilotes ; sur un PC professionnel ou géré par une organisation, des règles peuvent empêcher les modifications.

> Le script modifie réellement Windows. Certaines options réduisent les protections ; les désinstallations et le nettoyage peuvent supprimer des données. Un point de restauration ne remplace pas une sauvegarde de vos fichiers.

## 🚀 Démarrage rapide

Collez cette commande dans **PowerShell**, puis acceptez la demande d'administration :

```powershell
irm https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main/launcher.ps1 | iex
```

Le lanceur résout la révision publiée via l’API GitHub, télécharge le script de cette révision et l'ouvre dans une fenêtre administrateur. Vous pouvez aussi [télécharger All in One.cmd](https://raw.githubusercontent.com/kaylerberserk/WindowsOptimizer/main/All%20in%20One.cmd) et l'exécuter en tant qu'administrateur.

### Premier parcours

1. Créez un point de restauration avec **[R]**.
2. Appuyez sur **[O] Tout optimiser** pour voir la proposition. Le script reprend l’usage et l’énergie enregistrés pour ce compte. Sans profil lisible, il propose **Normal + Éco**.
3. Si la proposition convient, appuyez sur **[O]** pour lancer. **[M]** annule avant toute application.

Vous jouez sur ce PC ? **[J]** propose Gaming avec Performance max sur fixe ou Éco sur portable. **[B]** revient au quotidien (Normal + Éco). **[E]** change uniquement l’énergie. Vous pouvez ajuster ces deux [axes](#usage-et-énergie--tout-optimiser) sans quitter l’écran.

**[P]** permet de choisir une option à la fois parmi six. Après chaque réponse, vous revenez au résumé. **[P] → [R]** efface toutes les demandes en attente. Par défaut, le script conserve ces choix. Les modifier se fait en dernier, car changer de profil ou d’énergie réinitialise ces options sur « Conserver ». Une désactivation demandée lors d’une utilisation précédente n’est jamais reconduite automatiquement.

Pour des préférences limitées avec sauvegarde ciblée, utilisez **[G] → [P]**. Le [retour arrière](#retour-arrière) reste partiel.

### Préférences Windows avec sauvegarde — [G] → [P]

Les stratégies de confidentialité, de navigateurs et de Widgets peuvent concerner **tous les comptes Windows**. Une restauration peut donc modifier les réglages d'autres comptes ; des captures prises par plusieurs comptes peuvent se contredire.

Les valeurs `HKCU`, les applications retirées individuellement et les fichiers Valorant visent le **compte du processus élevé**, affiché avant les choix. Si l'UAC demande les identifiants d'un autre administrateur, c'est son profil qui change. Utilisez le compte à modifier.

<details>
<summary>Effets des quatre choix, sauvegarde et récupération</summary>

**[G] → [P]** pose quatre questions puis demande confirmation. Il préserve les protections Windows, les pilotes, l'affichage, l'accessibilité, les plans d'alimentation, la compression mémoire et la veille. Il ne supprime aucune application, ne désactive aucun service ni tâche, et ne modifie ni `hosts` ni le nettoyage automatique.

| Choix | Effet et limite |
|---|---|
| Confidentialité | Diagnostics facultatifs, identifiant publicitaire, personnalisation, suggestions et highlights de recherche réduits. `AllowTelemetry=1` sur Home/Pro et `0` sur Enterprise/Education ; un `0` préexistant est conservé. Home et certaines stratégies ont des limites d'application. Edge `DiagnosticData=0` et `PersonalizationReportingEnabled=0`, Chrome `MetricsReportingEnabled=0`. Publicités Edge coupées : recommandations, Spotlight, invites navigateur par défaut et bouton Acrobat. Shopping, Rewards et le contenu du nouvel onglet sont préservés. Sites suggérés retirés du menu Démarrer (Pro et plus). Cela ne prouve pas l'absence de toute collecte. |
| Navigateurs | Edge : démarrage rapide et arrière-plan coupés, préchargements limités. Chrome : mode arrière-plan coupé. Les extensions/notifications après fermeture peuvent s'arrêter et l'ouverture suivante peut être plus lente. WebView2 reste disponible pour les applications. |
| Widgets | Stratégie Windows 11 `Dsh\AllowNewsAndInterests=0`. Sur certaines versions, Windows refuse l'écriture même en administrateur : le script le signale, sans désactiver une protection pour forcer le réglage. |
| Runtimes, facultatifs | Vérification/installation des redistribuables Visual C++ et DirectX officiels signés. Les logiciels installés ne sont pas annulés par la restauration des valeurs. |

La relecture du registre prouve le stockage, pas la prise en compte de toutes les politiques. Vérifiez aussi `edge://policy`, `chrome://policy` et les Paramètres Windows : les stratégies d'entreprise et certaines protections Windows peuvent imposer une autre valeur, sans contournement automatique.

**[G] → [9] → [1]** restaure les valeurs ou absences sauvegardées par ce parcours. Chaque valeur est capturée à sa première application : un groupe choisi plus tard est capturé à ce moment-là. La capture reste sous `%ProgramData%\WindowsOptimizer\Backups\recommended-<SID>.json`, même après restauration. Elle est liée au PC et au compte élevé, y compris pour les stratégies communes à tous les comptes. Une capture absente, incompatible ou illisible bloque la restauration ; un type de registre inattendu est préservé et signalé.

Sur un PC déjà modifié par une version précédente du script, la capture conserve cet état modifié. **[G] → [9] → [2]** propose de retirer le refus NTFS Everyone sur `store.db` et de réactiver les tâches fonctionnelles anciennement ciblées : famille, synchronisation, Work Folders, licences et diagnostics utiles. Ce sont des corrections, sans restauration exacte ni traitement des autres anciens réglages. La confirmation avertit que les refus Everyone personnalisés seraient aussi retirés. Defender, UAC et protections noyau ont des actions de récupération distinctes. Aucun mode ne récupère les données supprimées.

</details>

### Vérifier mon PC et corriger — [V]

Ouvrez **[V]** quand vous voulez : après une mise à jour de Windows ou d'un pilote, ou si vous avez utilisé une ancienne version du script. L'écran analyse le PC sans rien modifier, puis répond à trois questions.

| Question | Ce qui est vérifié |
|---|---|
| Reste-t-il des réglages obsolètes ? | Ce que les anciennes versions écrivaient et que le script n'utilise plus, avec la valeur exacte : registre, tâches, services, réseau, énergie des appareils, pare-feu et Defender. |
| Des protections sont-elles restées affaiblies ? | Les protections Windows coupées par d'anciennes versions, à remettre comme Windows. |
| Votre profil est-il toujours en place ? | Chaque valeur est comparée à celle relevée après **Tout optimiser** : registre, services, plan d'alimentation, carte réseau, carte graphique et TCP. |

| Choix | Effet |
|---|---|
| **[1] Corriger, conseillé** | Retire les restes techniques, remet les protections affaiblies et nettoie les anciennes préférences non encore traitées. Si le profil a changé, propose de le réappliquer sans toucher à Defender, à l'UAC, aux protections, aux animations ni à l'IA. |
| **[2] Avec les préférences** | Remet aussi à la valeur de Windows les préférences posées par les anciennes versions, y compris celles revenues après un premier nettoyage. |
| **[3] Valeur par valeur** | Explique chaque réglage et donne un conseil, même pour ceux d'origine incertaine. **O** applique, Entrée conserve. |
| **[4] Annuler** | Rétablit le dernier lot corrigé sur ce PC avec ce compte, même après un redémarrage, ainsi que l'état initial sauvegardé des services modifiés par la section **[1]** (et, le cas échéant, l'ancien mode d'alimentation ou `DisableCoInstallers`). Une valeur modifiée depuis est préservée ; si elle bloque la fin, vous pouvez passer au lot précédent. |
| **[5] Détails** | Liste tout, avec le plan d'alimentation, le timer, NTFS et, sur NVIDIA, le profil global. Le script peut alors télécharger temporairement Profile Inspector. |

**Tout optimiser** commence par remettre automatiquement à la valeur de Windows ce que les anciennes versions ont laissé — réglages techniques, anciennes protections affaiblies et premières préférences comprises, sans question supplémentaire — **avant** d'appliquer vos réglages actuels, puis enregistre votre profil pour ce suivi.

- **Si vous aviez choisi vous-même exactement la même valeur**, elle repasse aussi à celle de Windows. **[4]** annule tout le lot.
- **Une préférence n'est remise qu'une fois.** Si vous l'annulez ou la remettez ensuite, **Tout optimiser** n'y touche plus : seul **[2]** la propose encore. Pour les réglages communs au PC, ce choix vaut pour tous les comptes.
- **Plusieurs comptes** : lancez **Tout optimiser** une fois depuis chaque session. Avec le mot de passe d'un autre compte, ce sont les préférences de cet autre compte qui changent ; le script le signale.
- **Si le PC s'éteint pendant le nettoyage**, relancez **Tout optimiser** : il termine le travail et les deux lots restent annulables.
- **Restent en place** : la mise à l'échelle de l'écran, le verrouillage numérique, le démarrage rapide de Windows, l'hyperviseur et les réglages qu'un outil comme MSI Afterburner peut écrire.
- **Ne peuvent pas être recréées** : les applications désinstallées et les tâches de mise à jour d'Edge supprimées par d'anciennes versions.

<details>
<summary>Limites et sauvegarde</summary>

- Une valeur identique à un ancien réglage peut venir de Windows, d'un pilote ou de vous. En cas de doute, choisissez **[3]**. Les changements machine touchent tous les comptes.
- Le suivi compare les valeurs directement lisibles. Il ne relit ni les fichiers, ni les tâches planifiées, ni les options de démarrage, ni le profil NVIDIA. Un écart peut être votre propre choix.
- Les options de démarrage (BCD), les profils NVIDIA et les plans d'alimentation en double sont signalés, jamais modifiés ici.
- La sauvegarde est écrite avant toute correction sous `HKLM\SOFTWARE\WindowsOptimizer\Recuperation`, par compte, puis chaque valeur est relue. Redémarrez après une correction ou une annulation.

</details>

### Installation des runtimes

<details>
<summary>Installation automatique, contrôles et journaux</summary>

**Tout optimiser** installe les composants manquants en arrière-plan pendant les sections système/mémoire/disques/GPU, puis attend leur fin avant le réseau. Si ce lancement échoue, il reprend au premier plan, comme les menus runtimes et **[G] → [P]**. Les signatures Microsoft et l'installation restent contrôlées ; les échecs indiquent le journal `%TEMP%\WinOpt_Runtimes_*\runtime.log`.

Visual C++ est considéré présent à partir de 14.40 pour chaque architecture ; DirectX June 2010 exige toutes ses DLL. Sinon, l'installateur officiel est lancé.

</details>

## 🛠️ Profils et fonctionnalités

### Usage et énergie — Tout optimiser

Vérifiez l’usage et l’énergie proposés avant de lancer. Les sections **[1] à [7]** ne demandent que les profils dont elles ont besoin.

| Choix | Effet |
|---|---|
| **Gaming** | Réglages jeu et latence : carte graphique, clavier, souris, réseau. Convient aussi à un PC qui sert à jouer et à travailler. |
| **Normal** | Annule les réglages propres à Gaming. |
| **Eco** | Plan Équilibré et économies d'énergie. |
| **Performance Max** | Performances maximales, au prix de plus de consommation et de chaleur. |

**Normal + Eco** est la combinaison la plus prudente. Changer de profil annule seulement les réglages propres à l'ancien profil : Windows n'est pas remis à zéro.

### Effets à connaître dans les profils

- **Tous les profils** : moins de suggestions, d'historique (Explorateur, recherche) et de diagnostics Edge ; le son ne baisse plus pendant les appels. La recherche Windows reste disponible. Normal et Eco ne les rétablissent pas tous.
- **Navigateurs** : l'accélération matérielle, QUIC et le DNS sécurisé automatique restent gérés nativement par Edge et Chrome (vous pouvez par exemple couper l'accélération graphique pour partager un flux protégé). Les réglages de préchargement, d'onglets en veille, d'économiseur d'énergie et d'arrière-plan (`[G] → [P]`) passent par le canal recommandé (`\Recommended`) : la valeur conseillée est proposée sans bloquer vos paramètres.
- **Portable en Normal + Eco** : le journal de batterie et la page Alimentation et batterie des Paramètres restent fonctionnels. Aucun profil ne modifie l'hibernation ni le démarrage rapide.
- **Normal + Eco** : le mode d'alimentation Windows est remis sur Équilibré (les surcharges « Performances maximales » sont retirées ; l'ancien mode est sauvegardé pour restauration via **[V] → [4]**), le Wi-Fi reste en économie d'énergie sur batterie (0 sur secteur, 2 sur batterie). Sur portable, le lissage TCP (pacing) est activé et la compression mémoire reste active même au-delà de 8 Go de RAM.
- **Réseau, Performance Max** : économies d'énergie de la carte réseau réduites, selon ce que propose le pilote ; avec Gaming, regroupement des paquets (RSC, LSO) coupé en plus.
- **Menu Réseau [5] et Tout optimiser** demandent la désactivation d’ECN pour TCP. Performance Max écarte le travail de la carte réseau du premier cœur du processeur, si le pilote l’accepte. Éco restaure les valeurs sauvegardées pour le délai de connexion TCP, le nombre de retransmissions, les algorithmes de congestion et la répartition RSS par carte. Sans sauvegarde, ces réglages restent en place.
- **Gaming** demande la fréquence de rafraîchissement variable (VRR) pour les jeux et écrans compatibles. Tous les profils laissent Windows gérer les accusés de réception TCP, gardent les files d’attente de la souris et du clavier à la valeur de Windows et préservent la mise à l’échelle de l’affichage. Normal restaure les trois préférences DirectX sauvegardées par Gaming et conserve les autres options.
- **Gaming et PC fixes** : compression mémoire coupée au-delà de 8 Go de RAM, activée jusqu'à 8 Go. **Portable en Normal + Eco** : compression mémoire conservée active même au-delà de 8 Go.
- **Performance Max** : économies d'énergie des disques coupées (Eco les rétablit).
- Dans **Tout optimiser**, répondre **N** à la question sur Defender conserve ses réglages et ceux de SmartScreen, même en Performance Max. Si vous répondez **O** et que Windows bloque l’arrêt, Performance Max allège les analyses à la place : 5 % du processeur visés, priorité basse, sans analyse hebdomadaire, fichiers réseau et amovibles ignorés. **[G] → [9] → [3]** permet de restaurer les anciens réglages d’analyse sauvegardés.
- Defender peut signaler les modifications du fichier **hosts**. Le script ne crée plus d’exclusion automatique. **[G] → [9] → [6]** permet de supprimer après confirmation toute exclusion de ce chemin exact, y compris une exclusion personnelle. **[G] → [9] → [7]** retire uniquement le bloc de télémétrie délimité par `# Telemetry Block Start` / `# Telemetry Block End`, en conservant vos autres entrées.
- **Menu contextuel** : ajoute « Devenir Propriétaire » aux fichiers et dossiers (prise de possession `takeown`/`icacls`) ; choisi dans **[8]**, le mode **Défaut Windows** restaure l'état capturé.

### Menu principal

| Touche | Section | Fonction |
|---|---|---|
| **[O]** | Tout optimiser | Nettoie les anciens réglages, applique le profil choisi (Usage + Énergie) et propose **[P]** pour personnaliser les options Windows. |
| **[V]** | Vérifier mon PC | Cherche les restes d'anciennes versions, les protections affaiblies et les réglages qui ont changé, puis propose de corriger ou d'annuler. |
| **[A]** | Outils et réglages avancés | Affiche le matériel, les sections manuelles et les outils ci-dessous. |
| **[Q]** | Quitter | Ferme le script. |

Si le préchargement reste grisé dans Edge, consultez `edge://policy` puis vos extensions. La section Système retire les anciens verrous d’arrière-plan si la sauvegarde de ce compte confirme leur absence initiale et si leur valeur n’a pas changé.

### Outils et raccourcis

Ces touches fonctionnent aussi directement au menu principal. Utilisez **Maj + chiffre** sur un clavier AZERTY ou le pavé numérique.

| Touche | Section | Fonction |
|---|---|---|
| **[R]** | Point de restauration | Crée un point de restauration système. |
| **[G]** | Gestion Windows | Accède aux options de maintenance (Defender, UAC, animations, IA, apps, préférences, récupération, Valorant). |
| **[N]** | Nettoyage avancé | Supprime temporaires, caches, rapports et contenu de la corbeille. La suppression de `Windows.old` demande une confirmation séparée. |
| **[W]** | MAS | Lance l'outil externe MAS, à utiliser dans le respect des licences Windows/Office. |
| **[T]** | WinUtil | Lance l'outil externe WinUtil. |
| **[1] à [8]** | Sections manuelles | Système, mémoire, disques, carte graphique, réseau, clavier et souris, énergie et protections. |

### Protections Windows — menu [8]

Ce mode est indépendant du profil d'énergie Performance Max. Pour un usage courant, gardez les protections actuelles.

| Mode | Effet |
|---|---|
| **Défaut Windows** | Rétablit les réglages de sécurité capturés au premier changement, ou les valeurs par défaut si rien n'a été capturé. |
| **Gaming** | Active VBS et l'intégrité de la mémoire (HVCI), mais réduit d'autres protections. |
| **Performance Max** | Désactive VBS, HVCI et d'autres protections. Déconseillé au quotidien. |

Dans **Tout optimiser**, l'option Protections Windows applique Gaming pour l'usage Gaming, ou Défaut Windows pour l'usage Normal. Performance Max ne se choisit que dans le menu [8].

- Certains jeux et anti-cheats exigent VBS/HVCI, TPM ou Secure Boot. Les règles d'entreprise peuvent aussi bloquer certains changements.
- La protection LSA reste active (à partir de Windows 11 22H2). Si un ancien réglage l'a verrouillée dans l'UEFI, seule une procédure Microsoft depuis la récupération peut retirer ce verrou.
- Defender et UAC se règlent à part. Les instantanés Recall supprimés ne sont pas récupérables.

### Gestion Windows — menu [G]

| Touche | Option | Effet |
|---|---|---|
| **[1]** | Windows Defender | Active ou désactive les protections ; un état partiel est signalé si toutes les modifications ne sont pas appliquées. |
| **[2]** | UAC | Modifie les notifications du contrôle de compte utilisateur. |
| **[3]** | Animations | Active ou désactive les animations de l'interface. |
| **[4]** | IA et Widgets | Gère Copilot, l'IA du Bloc-notes, les Widgets et Recall selon la version de Windows, et séparément l'IA d'Edge et de Chrome (Gemini, modèles IA locaux). Désactiver Recall supprime ses instantanés enregistrés. |
| **[5]** | OneDrive | Désinstalle OneDrive et arrête la synchronisation. Le dossier local OneDrive est supprimé, sauf si un dossier utilisateur (Bureau, Documents, Images…) y est rangé. |
| **[6]** | Microsoft Edge | Désinstalle Edge en conservant WebView2. Certaines fonctions Windows et applications web peuvent être affectées. |
| **[7]** | Runtimes | Installe les composants Visual C++ et DirectX manquants. |
| **[8]** | Applications | Choix individuels pour le compte élevé affiché ; ancien lot tous comptes via **[A] Avancé**. |
| **[9]** | Récupération | Restaure les préférences sauvegardées, propose les corrections ciblées et les réactivations de sécurité. |
| **[E]** | Récupération Edge | Restaure uniquement Shopping, Rewards et le contenu du nouvel onglet à partir de la première sauvegarde de ce compte, si la stratégie vaut encore zéro. Sans sauvegarde, aucune suppression. Les stratégies machine touchent tous les comptes. |
| **[P]** | Préférences Windows | Quatre questions : confidentialité, navigateurs, Widgets et composants de jeux, puis récapitulatif avec sauvegarde ciblée. |
| **[V]** | Valorant | Applique explicitement le profil fourni ou restaure les fichiers sauvegardés, jeu fermé. |
| **[M]** | Retour | Revient au menu principal. |

## ❓ Questions fréquentes

Cliquez sur une question pour afficher sa réponse.

<details>
<summary><strong>Quel gain de FPS attendre ?</strong></summary>

Le résultat dépend du matériel, des pilotes, des logiciels et de la charge. Aucun gain de FPS n'est garanti : comparez vos jeux avant et après avec les mêmes réglages.

</details>

<details>
<summary><strong>Est-ce sans risque pour mon PC ?</strong></summary>

Des incompatibilités sont possibles après des changements de services, de réseau ou de sécurité. Vous pouvez appliquer les sections séparément et éviter les désinstallations ou les options sensibles dont vous n'avez pas besoin.

</details>

<details>
<summary><strong>Est-ce compatible avec Valorant, FACEIT et les autres anti-cheats ?</strong></summary>

La compatibilité dépend du jeu et des exigences de son anti-cheat. Le mode de sécurité Gaming active VBS et l'intégrité de la mémoire ; Performance Max les désactive et peut empêcher certains jeux de démarrer. Aucun mode ne garantit la compatibilité avec tous les jeux.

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

Il ne cible pas les dossiers Documents, Images ou Vidéos actuels, mais vide la corbeille et supprime des caches et fichiers de diagnostic. La suppression de `Windows.old`, proposée séparément, peut effacer d'anciennes données et retire la possibilité de revenir à la précédente installation de Windows par ce dossier.

</details>

<details>
<summary><strong>Quelles applications sont supprimées ?</strong></summary>

**[G] → [8]** propose séparément Copilot moderne, Clipchamp, Teams, le nouvel Outlook, Solitaire et News pour le compte élevé affiché. Les autres comptes et le provisionnement sont conservés. Les fonctions Copilot d'Edge, du Web et de Microsoft 365 sont distinctes. **[A] Avancé** conserve l'ancien lot pour tous les utilisateurs avec confirmation, dont Skype, Cartes et Candy Crush si présents. Edge et OneDrive ont leurs options séparées ; Windows Update, Store et WebView2 sont conservés. Une désinstallation peut perdre des données locales : réinstaller depuis le Store ne les récupère pas.

</details>

<a id="outils-automatiques"></a>

<details>
<summary><strong>Quels outils se lancent automatiquement ?</strong></summary>

- **Gaming + Performance Max** applique les réglages du profil NVIDIA sans remplacer les personnalisations détectées. Le mode faible latence vise **Ultra**. Si un autre choix personnel est détecté, le script conserve l’ensemble des réglages de latence. Il vérifie Ultra en relisant le profil global. Un jeu avec Reflex peut utiliser son propre réglage. Gaming + Éco laisse le profil en place. Normal demande le retour aux valeurs du pilote pour les réglages enregistrés par cette version et encore identiques.
- **Récupération NVIDIA**. Les versions antérieures ne conservaient pas la liste des modifications effectuées. Dans NVIDIA Profile Inspector, exportez vos profils avant de modifier le profil de base. Vérifiez notamment G-SYNC, VRR, rBAR, DLSS, la limite de fréquence et la mémoire CUDA. Rétablissez individuellement les valeurs du pilote que vous reconnaissez. Les 21 entrées retirées du fichier ne sont pas effacées automatiquement.
- **Navigateurs**. L'accélération matérielle, QUIC et le DNS sécurisé ne sont plus forcés par stratégie obligatoire (leurs boutons restent modifiables sauf si une autre stratégie ou extension les contrôle). La section système suggère le préchargement Edge et Chrome via `\Recommended` en l’absence de stratégie. Sur un PC fixe, Normal + Performance Max suggère via `\Recommended` la désactivation des onglets en veille (Edge), de l'économiseur de mémoire (Chrome) et de l’économiseur d’énergie, tout en laissant chaque bouton modifiable dans les paramètres du navigateur. Les autres profils retirent ces valeurs recommandées si elles sont encore inchangées. **[G] → [P]** utilise aussi `\Recommended` pour limiter le démarrage rapide et l'arrière-plan sans griser les réglages.
- **Valorant** ne change qu'avec **[G] → [V]**, jeu fermé : tous les comptes Valorant du profil Windows élevé reçoivent plein écran, qualité minimale et VSync/HDR coupés. Résolution et clés non ciblées sont conservées. La restauration remplace les fichiers entiers par leur première sauvegarde `.winopt-backup`, écrasant les modifications ultérieures.
- **Performance Max** lance SetTimerResolution et ajoute un raccourci de démarrage. Le calibrage automatique estime la plus petite valeur régulière de votre PC entre 0,500 et 0,550 ms (jusqu’à 1,000 ms si le matériel ne descend pas plus bas), en environ 1,7 s estimées en simulation (~3,9 s en VM démarrage PowerShell et lancement inclus ; durée isolée sur PC réel non mesurée), sans intervention. Si le réglage de démarrage nécessite un redémarrage, pendant **Tout optimiser**, si un autre programme occupe déjà le timer, ou si la session est trop bruitée (plafond 0,550 ms ou > 40 % de réveils tardifs au plateau), le calibrage utilise temporairement 0,5275 ms et réessaie automatiquement à la connexion suivante (jusqu’à 3 nouvelles tentatives pour le bruit, avant de garder un raccourci direct à 0,5275 ms jusqu’à la prochaine demande de Performance Max). Éco retire le raccourci et les fichiers de calibrage. Un jeu qui demande lui-même 0,5 ms l’emporte tant qu’il tourne. Ces mesures ne prédisent pas la latence en jeu.
- Le profil O&O ShutUp10 (`Tools/`), GoInterruptPolicy, MeasureSleep et les modèles de `Game Configs/` sont fournis dans le dépôt mais ne sont ni exécutés ni appliqués automatiquement.

</details>

<a id="retour-arrière"></a>

<details>
<summary><strong>Puis-je revenir en arrière ?</strong></summary>

**[G] → [9] → [1]** restaure les préférences sauvegardées par **[G] → [P]**. Normal/Eco et Défaut Windows ne restaurent que leurs réglages pris en charge. Aucun parcours ne remet tout Windows à zéro ; les fichiers supprimés et données perdues lors d'une désinstallation exigent une sauvegarde.

Pour le menu « Devenir Propriétaire », une capture ancienne ou altérée dont la provenance ne peut pas être vérifiée est conservée, mais bloque tout nouvel ajout et toute restauration automatique de ce menu. Défaut Windows peut reprendre le nettoyage interrompu d’une restauration déjà vérifiée.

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
