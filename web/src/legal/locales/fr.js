// French translation of the English policies. The English version prevails (see `notice`).
export default ({ seller, price, updated, supportEmail }) => {
  const contact = supportEmail ? `${supportEmail} / ` : ''
  return {
    back: '← Retour à DDalGGak',
    updated: `Dernière mise à jour : ${updated}`,
    language: 'Langue',
    notice: 'Cette traduction est fournie par souci de commodité. En cas de divergence avec la version anglaise, la version anglaise prévaut.',
    terms: {
      title: 'Conditions d\'utilisation',
      sections: [
        ['Vendeur', `DDalGGak (l'« Application ») est conçue et vendue par ${seller} (le « Vendeur »).`],
        ['Commerçant officiel', 'Notre processus de commande est assuré par notre revendeur en ligne Paddle.com. Paddle.com est le commerçant officiel (Merchant of Record) pour toutes nos commandes. Paddle prend en charge toutes les demandes d\'assistance client et gère les retours. Les conditions d\'achat de Paddle (paddle.com/legal/checkout-buyer-terms) s\'appliquent également à votre achat.'],
        ['Produit et tarif', `L'Application est un logiciel pour macOS et Windows vendu pour un paiement unique de ${price} (des taxes peuvent s'appliquer) ; un seul achat comprend les deux versions. Il ne s'agit pas d'un abonnement et aucun frais supplémentaire n'est requis.`],
        ['Licence', 'Vous pouvez installer et utiliser l\'Application sur les ordinateurs Mac et PC Windows que vous utilisez, à des fins personnelles ou commerciales, sans limite de durée. Vous ne pouvez pas revendre, redistribuer ou partager l\'Application ou ses fichiers de téléchargement.'],
        ['Configuration requise', 'La version Mac fonctionne sur les Mac Apple Silicon (M1 ou version ultérieure) sous macOS 14 Sonoma ou version ultérieure ; la version Windows fonctionne sous Windows 10 ou 11 64 bits (x64). L\'Application n\'a pas de signature de code par Apple ou Microsoft ; sa première ouverture nécessite donc votre autorisation. Sur Mac, elle a besoin de l\'autorisation Surveillance de l\'entrée (sur certaines configurations également Accessibilité) pour émettre des sons.'],
        ['Mises à jour', 'Les nouvelles versions peuvent être annoncées par e-mail à l\'adresse utilisée lors de l\'achat, mais aucune fonctionnalité spécifique ni période de mise à jour n\'est garantie. L\'Application ne comporte pas de système de mise à jour automatique.'],
        ['Remboursements', 'Vous pouvez obtenir un remboursement intégral pour quelque motif que ce soit dans les 14 jours suivant l\'achat. Consultez la politique de remboursement.'],
        ['Exclusion de garantie', 'L\'Application est fournie « en l\'état ». Dans toute la mesure permise par la loi, le Vendeur décline toute responsabilité pour les dommages indirects ou accessoires, et la responsabilité totale du Vendeur est limitée au montant que vous avez payé. Aucune clause des présentes ne saurait limiter vos droits légaux en tant que consommateur.'],
        ['Contact', `Contactez ${contact}l'assistance Paddle pour les commandes, sur paddle.net.`],
      ],
    },
    privacy: {
      title: 'Politique de confidentialité',
      sections: [
        ['Responsable du traitement', `Cette politique s'applique au site web et aux applications macOS et Windows DDalGGak exploités par ${seller}.`],
        ['Données traitées par l\'application', 'Pour émettre des sons, l\'application utilise uniquement le signal de pression des touches (le code de touche) sur votre ordinateur. Elle n\'enregistre ni ne transmet les caractères saisis, l\'historique des frappes, le presse-papiers, le contenu de l\'écran ou les titres des fenêtres. Seuls les réglages tels que le switch sélectionné et le volume sont enregistrés dans ~/Library/Application Support/DDalGGak sur Mac ou %APPDATA%\\DDalGGak sur Windows. L\'application ne comporte aucune fonctionnalité réseau, d\'analyse, de publicité ou de rapport de plantage.'],
        ['Site web', 'Ce site web ne dépose aucun cookie propre et n\'utilise aucun outil d\'analyse. Cliquer sur le bouton d\'achat charge le module de paiement Paddle (Paddle.js), qui peut utiliser des cookies pour le traitement des paiements et la prévention des fraudes. Seul votre choix de langue est conservé dans le localStorage de votre navigateur. Les polices web sont chargées depuis Google Fonts, qui peut recevoir des données de connexion telles que votre adresse IP.'],
        ['Paiements', 'Les paiements sont traités par Paddle, le commerçant officiel (Merchant of Record). Paddle recueille les informations de facturation telles que le nom, l\'adresse e-mail, le moyen de paiement et le pays, et les traite selon sa propre politique de confidentialité (paddle.com/legal/privacy). Le Vendeur reçoit votre e-mail et les détails de la commande de Paddle pour la confirmation de commande et l\'assistance et les conserve dans une base de données chez notre hébergeur, Cloudflare ; le Vendeur ne reçoit jamais votre numéro de carte bancaire. Lors du téléchargement, le numéro de commande est vérifié auprès de Paddle pour confirmer le paiement, et le navigateur d\'achat conserve le numéro de commande dans localStorage afin de vous permettre de télécharger à nouveau.'],
        ['Utilisation et conservation', 'L\'e-mail de l\'acheteur et les détails de la commande sont utilisés uniquement pour confirmer les commandes, annoncer les téléchargements et les mises à jour, assurer l\'assistance, traiter les remboursements et respecter les obligations légales. Ils ne sont jamais vendus et sont supprimés après expiration des délais légaux de conservation.'],
        ['Vos droits', `Pour accéder à vos données, les rectifier ou les supprimer, contactez ${contact}l'assistance Paddle pour les commandes, sur paddle.net.`],
      ],
    },
    refund: {
      title: 'Politique de remboursement',
      sections: [
        ['Garantie de remboursement de 14 jours', 'Vous pouvez demander un remboursement intégral pour quelque motif que ce soit dans les 14 jours suivant votre achat.'],
        ['Comment faire une demande', `Retrouvez votre commande sur paddle.net et demandez un remboursement, ou utilisez le lien figurant dans votre e-mail de reçu.${supportEmail ? ` Vous pouvez également envoyer un e-mail à ${supportEmail}.` : ''}`],
        ['Traitement', 'Les remboursements sont émis par Paddle, le commerçant officiel (Merchant of Record), sur votre moyen de paiement d\'origine. Votre banque ou l\'émetteur de votre carte peut mettre quelques jours à faire apparaître le montant.'],
        ['Après 14 jours', 'Si l\'Application cesse de fonctionner sur une configuration prise en charge (macOS 14+ sur Apple Silicon ou Windows 10/11 64 bits) après 14 jours, écrivez à l\'assistance par e-mail et nous examinerons votre situation au cas par cas.'],
      ],
    },
  }
}
