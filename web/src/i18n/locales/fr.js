// French translation of the English site strings (BASE.en, EXTRA.en, GUIDE.en).
export default {
  base: {
    common: {
      langAria: "Langue",
      guideBtn: "Guide de sécurité du système",
      navLabel: "Menu principal",
      keyboardLabel: "Clavier virtuel",
      switchGroupLabel: "Sélectionner le profil acoustique du switch",
      resetLabel: "Réinitialiser les statistiques de frappe",
      closeLabel: "Fermer",
    },
    nav: {
      brand: "DDalGGak",
      subBrand: "딸깍",
      model: "MK-II AUDIO DESK",
      desk: "Le Desk",
      story: "Pourquoi ce projet",
      specs: "Spécifications",
      pricing: "Acheter (2 $)",
      buyNow: "Licence à vie pour 2 $",
    },
    hero: {
      badge: "● LIVE AUDIO CORE // 44.1kHz 16-BIT PCM",
      titleLine1: "Le clavier de votre ordinateur portable",
      titleLine2: "est désespérément monotone.",
      subtitle: "Le « thock » profond et marbré de votre clavier mécanique sur mesure vous manque quand vous tapez sur les touches plates d'un portable ? Pour deux dollars, transformez vos haut-parleurs intégrés ou vos écouteurs en une véritable merveille acoustique tactile.",
      ctaPrimary: "Obtenir l'accès à vie pour 2 $",
      ctaSecondary: "Essayer le Desk ci-dessous",
      hint: "Cliquez sur les touches ci-dessous ou commencez à taper librement sur votre vrai clavier dès maintenant.",
    },
    desk: {
      chassisTitle: "DD-65 CUSTOM AUDIO WORKSTATION",
      serial: "SERIES 2026 // NATIVE COREAUDIO",
      switchModuleLabel: "PROFIL ACOUSTIQUE DU SWITCH",
      modeLaptop: "Touches ciseaux pour portable",
      modeCream: "NovelKeys Cream (Thock lubrifié)",
      modeBoxWhite: "Kailh Box White (Clic net)",
      modeBrown: "Cherry MX Brown (Tactile classique)",
      modeRed: "Cherry MX Red (Linéaire fluide)",
      typingPrompt: "Tapez n'importe quoi ici. Écoutez le claquement net en fin de course...",
      statWpm: "VITESSE (WPM)",
      statStrokes: "FRAPPES TOTALES",
      statLatency: "LATENCE SYNTHÈSE",
      statMode: "ÉTAT DU MOTEUR",
      activeEngine: "Buffer direct 0,8 ms",
      repeatBlocked: "Répétition mitraillette bloquée",
    },
    story: {
      tag: "THE MANIFESTO",
      heading: "Impossible d'apporter un clavier de deux kilos en laiton dans un open space.",
      p1: "Nous adorons les claviers mécaniques sur mesure. Mais transporter un lourd clavier en aluminium dans un café calme ou une bibliothèque partagée est absurde — et vos collègues finiraient probablement par vous détester.",
      p2: "C'est pourquoi nous avons créé DDalGGak. C'est une micro-application native ultra-légère qui restitue la sensation mécanique exacte — le claquement de la lame tactile, le frottement de la tige en POM lubrifiée et la résonance sourde en fin de course — directement dans vos oreilles lorsque vous tapez sur n'importe quel clavier d'ordinateur portable.",
      quote: "« Aucun wrapper Electron de 500 Mo. Aucun abonnement mensuel. Juste un petit instrument natif et sincère que vous gardez pour toujours. »",
      points: [
        {
          num: "01",
          title: "Un réalisme acoustique qui trompe votre cerveau",
          desc: "Pas une simple boîte à sons statique. De véritables banques WAV à 44,1 kHz enregistrées en studio, avec micro-gigue organique de hauteur et panoramique stéréo binaural selon la position des touches."
        },
        {
          num: "02",
          title: "Réponse instantanée (moins de 0,8 ms pour planifier)",
          desc: "Les enregistrements préchargés sont joués directement via le moteur audio du système (CoreAudio sous macOS, WASAPI sous Windows) : les frappes rapides ne prennent jamais de retard. Sous macOS, le délai entre la frappe et la lecture programmée est inférieur à 0,8 ms."
        },
        {
          num: "03",
          title: "100 % hors ligne et économe en batterie",
          desc: "Application native de moins de 50 Mo en mémoire. Zéro socket réseau. Vos frappes de touches ne quittent jamais votre mémoire vive."
        }
      ]
    },
    specs: {
      tag: "ENGINEERING SPECIFICATIONS",
      title: "Spécifications techniques matérielles",
      subtitle: "Aucun artifice marketing. Uniquement des données d'ingénierie brutes et vérifiables.",
      items: [
        { label: "Échantillonnage audio", val: "44.1kHz 16-Bit Studio Uncompressed PCM" },
        { label: "Latence de programmation (macOS)", val: "Moins de 0,8 ms (frappe → lecture CoreAudio programmée ; latence du périphérique de sortie en sus)" },
        { label: "Spatialisation stéréo", val: "Panoramique binaural à 5 zones selon les codes de touches (champ stéréo)" },
        { label: "Logique de répétition de touche", val: "Suppression de la répétition lors du maintien physique d'une touche (HeldKey Tracker)" },
        { label: "Empreinte mémoire", val: "< 50 MB (≈0 % de CPU au repos)" },
        { label: "Accès réseau", val: "0 octet (les frappes et les réglages ne sont jamais transmis ; aucun suivi ni analyse)" },
        { label: "Compatibilité", val: "macOS 14 (Sonoma) ou ultérieur sur Apple Silicon (M1 ou ultérieur) / Windows 10 ou 11 (64 bits, x64)" },
        { label: "Modèle de licence", val: "2,00 $ en paiement unique (aucun abonnement ; nouvelles versions annoncées par e-mail d'achat)" }
      ]
    },
    pricing: {
      tag: "LIFETIME ALUMINUM PASS",
      title: "Le prix d'un café (2,00 $). Accès à vie.",
      subtitle: "Sans abonnement. Sans publicité. Un seul achat couvre Mac et Windows.",
      price: "$2.00",
      period: "Achat unique",
      badge: "TÉLÉCHARGEMENT IMMÉDIAT",
      features: [
        "Versions Mac (macOS 14+, Apple Silicon) et Windows 10/11 (64 bits) toutes deux incluses",
        "4 packs de sons de switchs enregistrés en studio (Box White, MX Brown, MX Red, NK Cream)",
        "Réglages du volume et des variations (gigue de hauteur/niveau), panoramique stéréo par touche",
        "Remboursement sans justification sous 14 jours"
      ],
      cta: "Acheter pour 2 $ et télécharger",
      ctaLoading: "Ouverture du paiement…",
      ctaUnavailable: "Paiement bientôt disponible",
      ctaError: "Impossible de charger la page de paiement. Désactivez votre bloqueur de publicités ou réessayez dans un instant.",
      note: "Le paiement est géré par Paddle. Le fichier zip se télécharge directement ici dès la fin du paiement.",
      alreadyBought: "Déjà acheté ?",
      downloadAgain: "Télécharger à nouveau :",
      guarantee: "Garantie de remboursement de 14 jours"
    },
    faq: {
      tag: "NO-BULLSHIT FAQ",
      title: "Des réponses claires à vos questions légitimes",
      items: [
        {
          q: "Comment puis-je télécharger l'application après le paiement ?",
          a: "Un bouton de téléchargement apparaît sur cette page dès la fin du paiement (Paddle vous envoie votre reçu par e-mail). Sur Mac, décompressez l'archive et déplacez DDalGGak.app dans le dossier Applications ; sur Windows, décompressez l'archive et lancez DDalGGak.exe. Suivez ensuite le « Guide de sécurité du système ». Dans le même navigateur, vous pouvez télécharger à nouveau l'application depuis la section des tarifs ; sur un autre appareil, envoyez un e-mail à l'assistance avec votre numéro de commande."
        },
        {
          q: "L'application enregistre-t-elle mes mots de passe ou ce que je tape ?",
          a: "Non. DDalGGak utilise uniquement les signaux de frappe (codes de touche) pour déclencher le son et n'enregistre jamais ce que vous tapez. Les mises à jour automatiques sont également désactivées dans cette version : rien n'est envoyé nulle part, y compris vos frappes et vos réglages."
        },
        {
          q: "Fonctionne-t-elle bien avec des écouteurs Bluetooth ?",
          a: "Oui, mais le Bluetooth présente par nature un délai de transmission sans fil d'environ 80 à 120 ms. Pour une réponse la plus immédiate possible, nous recommandons les haut-parleurs intégrés de votre ordinateur portable ou des écouteurs filaires."
        },
        {
          q: "Que faire si l'application ne s'ouvre pas ?",
          a: "L'application n'ayant pas de signature de code, la première ouverture nécessite votre accord. Sur Mac, l'émission sonore nécessite également l'autorisation Surveillance de l'entrée (certains Mac demandent aussi Accessibilité) ; Windows ne nécessite aucune autorisation supplémentaire. Suivez le « Guide de sécurité du système » en haut de page ; si le problème persiste, contactez l'assistance par e-mail. Dans les 14 jours suivant votre achat, vous pouvez obtenir un remboursement intégral, sans aucune justification (voir la politique de remboursement)."
        }
      ]
    },
    footer: {
      copy: "© 2026 DDalGGak (딸깍). Conçu avec passion pour les amateurs du son des touches.",
      buyLink: "Acheter pour 2 $",
      terms: "Conditions d'utilisation",
      privacy: "Politique de confidentialité",
      refund: "Remboursements",
      legalLabel: "Mentions légales",
      mor: "Le traitement de votre commande est assuré par notre revendeur en ligne Paddle.com. Paddle.com est le commerçant officiel (Merchant of Record) pour toutes nos commandes. Paddle gère toutes les demandes liées au service client et s'occupe des retours."
    }
  },
  extra: {
    desk: { soundHint: "Activez le son et appuyez sur une touche" },
    specs: {
      highlights: [
        { val: "<0.8", unit: "ms", label: "Latence de programmation" },
        { val: "<50", unit: "MB", label: "Empreinte mémoire" },
        { val: "0", unit: "byte", label: "Trafic réseau" },
        { val: "44.1", unit: "kHz", label: "Échantillonnage audio" }
      ],
      fullTable: "Spécifications complètes"
    }
  },
  guide: {
    guide: {
      title: "La première ouverture nécessite votre autorisation",
      subtitle: "DDalGGak ne dispose d'aucune signature de code d'Apple ou de Microsoft, votre système affiche donc un avertissement la première fois. Autorisez-le une seule fois en suivant les étapes ci-dessous adaptées à votre ordinateur et la question ne vous sera plus posée.",
      macTitle: "macOS 15 Sequoia ou version ultérieure",
      mac15: [
        "Déplacez DDalGGak.app dans le dossier Applications et ouvrez-le. Lorsque l'avertissement apparaît, cliquez sur [Terminé].",
        "Ouvrez Réglages Système → Confidentialité et sécurité.",
        "Dans la section Sécurité, cliquez sur [Ouvrir quand même] à côté de « DDalGGak a été bloqué », puis confirmez avec votre mot de passe ou Touch ID.",
        "Ouvrez à nouveau l'application et cliquez sur [Ouvrir] dans la boîte de dialogue."
      ],
      mac14Title: "macOS 14 Sonoma",
      mac14: "Faites un clic droit (ou Contrôle+clic) sur DDalGGak.app → [Ouvrir] → cliquez à nouveau sur [Ouvrir] dans la boîte de dialogue.",
      advTitle: "Utilisateurs avancés (Terminal)",
      advDesc: "Supprimez l'attribut de quarantaine pour que l'application s'ouvre sans avertissement.",
      cmd: "xattr -dr com.apple.quarantine /Applications/DDalGGak.app",
      permTitle: "Pour entendre les sons : autorisez la Surveillance de l'entrée",
      perm: [
        "Cliquez sur l'icône de clavier dans la barre des menus, puis sur [Check permission] pour ouvrir les Réglages Système.",
        "Dans Confidentialité et sécurité → Surveillance de l'entrée, activez DDalGGak. Si l'application demande également l'Accessibilité, activez-la de la même manière.",
        "Les sons démarrent automatiquement après un instant. Si ce n'est pas le cas, quittez puis rouvrez l'application."
      ],
      purchasedTitle: "Merci pour votre achat !",
      purchasedBody: "Téléchargez ci-dessous le fichier zip correspondant à votre ordinateur, décompressez-le et suivez les étapes suivantes. Un seul achat comprend à la fois les versions Mac et Windows. Vous pouvez le télécharger à nouveau à tout moment depuis la section des tarifs dans ce navigateur ; pour un autre appareil, envoyez un e-mail à l'assistance avec le numéro de commande ci-dessous.",
      downloadBtn: "Télécharger pour Mac (.zip)",
      downloadWinBtn: "Télécharger pour Windows (.zip)",
      winTitle: "Windows 10 / 11",
      win: [
        "Décompressez le fichier téléchargé et placez DDalGGak.exe dans le dossier de votre choix (par exemple, Documents).",
        "Lancez DDalGGak.exe. Si « Windows a protégé votre ordinateur » s'affiche, cliquez sur [Informations complémentaires] → [Exécuter quand même].",
        "Aucune autorisation supplémentaire n'est requise : les sons commencent immédiatement. Fermer la fenêtre laisse DDalGGak actif dans la zone de notification ; faites un clic droit sur son icône pour quitter."
      ],
      orderLabel: "Numéro de commande :",
      closeBtn: "Fermer"
    },
    pricing: {
      unsignedNote: "Sans signature de code : la première ouverture nécessite votre accord.",
      unsignedLink: "Voir comment faire"
    },
    footer: { support: "Assistance" },
    faqSupport: "Contacter l'assistance"
  }
}
