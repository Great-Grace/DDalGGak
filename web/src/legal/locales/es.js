// Spanish translation of the English policies. The English version prevails (see `notice`).
export default ({ seller, price, updated, supportEmail }) => {
  const contact = supportEmail ? `${supportEmail} / ` : ''
  return {
    back: '← Volver a DDalGGak',
    updated: `Última actualización: ${updated}`,
    language: 'Idioma',
    notice: 'Esta traducción se proporciona para tu comodidad. Si difiere de la versión en inglés, prevalecerá la versión en inglés.',
    terms: {
      title: 'Condiciones del servicio',
      sections: [
        ['Vendedor', `DDalGGak (la «App») es creada y vendida por ${seller} (el «Vendedor»).`],
        ['Comerciante registrado (Merchant of Record)', 'Nuestro proceso de pedido es gestionado por nuestro revendedor en línea Paddle.com. Paddle.com es el comerciante registrado (Merchant of Record) de todos nuestros pedidos. Paddle atiende todas las consultas de atención al cliente y gestiona las devoluciones. Las Condiciones para compradores de Paddle Checkout (paddle.com/legal/checkout-buyer-terms) también se aplican a tu compra.'],
        ['Producto y precio', `La App es un software para macOS y Windows vendido mediante un pago único de ${price} (pueden aplicarse impuestos); una sola compra incluye ambas versiones. No es una suscripción y no tiene cargos adicionales.`],
        ['Licencia', 'Puedes instalar y usar la App en los ordenadores Mac y PC con Windows que utilices, para fines personales o comerciales, sin límite de tiempo. No puedes revender, redistribuir ni compartir la App ni su descarga.'],
        ['Requisitos', 'La versión para Mac funciona en macOS 14 Sonoma o posterior en ordenadores Mac con Apple Silicon (M1 o posterior); la versión para Windows funciona en Windows 10 u 11 de 64 bits (x64). La App no cuenta con firma de código de Apple ni de Microsoft, por lo que la primera apertura requiere tu aprobación. En Mac necesita el permiso de Monitorización de entrada (en algunas configuraciones también Accesibilidad) para reproducir sonidos.'],
        ['Actualizaciones', 'Las nuevas versiones pueden ser anunciadas al correo electrónico utilizado en la compra, pero no se garantiza ninguna función específica ni período de actualizaciones. La App no cuenta con actualizador automático.'],
        ['Reembolsos', 'Puedes obtener un reembolso completo por cualquier motivo dentro de los 14 días posteriores a la compra. Consulta la Política de reembolso.'],
        ['Exención de responsabilidad', 'La App se proporciona «tal cual». En la medida permitida por la ley, el Vendedor no se hace responsable de daños indirectos o incidentales, y la responsabilidad total del Vendedor se limita al importe que hayas pagado. Nada en este documento limita tus derechos legales como consumidor.'],
        ['Contacto', `Ponte en contacto con ${contact}el servicio de asistencia para pedidos de Paddle en paddle.net.`],
      ],
    },
    privacy: {
      title: 'Política de privacidad',
      sections: [
        ['Responsable del tratamiento', `Esta política cubre el sitio web y las apps para macOS y Windows de DDalGGak operados por ${seller}.`],
        ['Qué datos procesa la app', 'Para reproducir sonidos, la app utiliza únicamente en tu ordenador la señal de que se ha presionado una tecla (el código de tecla). No almacena ni transmite caracteres escritos, historial de pulsaciones, portapapeles, contenido de la pantalla ni títulos de ventanas. Solo se guardan ajustes como el interruptor seleccionado y el volumen, en ~/Library/Application Support/DDalGGak en Mac o en %APPDATA%\\DDalGGak en Windows. La app no tiene funciones de red, análisis, publicidad ni informes de errores.'],
        ['Sitio web', 'Este sitio web no utiliza cookies propias ni herramientas de análisis. Al hacer clic en el botón de compra se carga la pantalla de pago de Paddle (Paddle.js), que puede utilizar cookies para el procesamiento de pagos y la prevención del fraude. Solo tu selección de idioma se conserva en el localStorage de tu navegador. Las fuentes web se cargan desde Google Fonts, que puede recibir datos de conexión como tu dirección IP.'],
        ['Pagos', 'Los pagos son procesados por Paddle, el comerciante registrado (Merchant of Record). Paddle recopila datos de facturación como nombre, correo electrónico, método de pago y país, y los trata conforme a su política de privacidad (paddle.com/legal/privacy). El Vendedor recibe tu correo electrónico y los detalles del pedido a través de Paddle para la confirmación de la compra y la asistencia técnica y los conserva en una base de datos en nuestro proveedor de alojamiento, Cloudflare; el Vendedor nunca recibe el número de tu tarjeta. Al descargar, se verifica el ID del pedido con Paddle para confirmar el pago, y el navegador donde se realizó la compra guarda el ID del pedido en localStorage para que pueda volver a descargarlo.'],
        ['Uso y conservación', 'El correo electrónico del comprador y los detalles del pedido se utilizan únicamente para confirmar pedidos, anunciar descargas y actualizaciones, ofrecer soporte, tramitar reembolsos y cumplir con obligaciones legales. Nunca se venden, y se eliminan una vez transcurrido el período de conservación legalmente exigido.'],
        ['Tus derechos', `Para acceder a tus datos, rectificarlos o eliminarlos, ponte en contacto con ${contact}el servicio de asistencia para pedidos de Paddle en paddle.net.`],
      ],
    },
    refund: {
      title: 'Política de reembolso',
      sections: [
        ['Garantía de reembolso de 14 días', 'Puedes solicitar un reembolso completo por cualquier motivo dentro de los 14 días posteriores a la compra.'],
        ['Cómo solicitarlo', `Busca tu pedido en paddle.net y solicita un reembolso, o utiliza el enlace en el correo electrónico de tu recibo.${supportEmail ? ` También puedes enviar un correo a ${supportEmail}.` : ''}`],
        ['Procesamiento', 'Los reembolsos son emitidos por Paddle, el comerciante registrado (Merchant of Record), a tu método de pago original. Tu banco o entidad emisora de la tarjeta puede tardar unos días en reflejarlo.'],
        ['Después de 14 días', 'Si la App deja de funcionar en un entorno compatible (macOS 14+ en Apple Silicon, o Windows 10/11 de 64 bits) transcurridos los 14 días, envía un correo a soporte y revisaremos tu caso individualmente.'],
      ],
    },
  }
}
