import 'package:flutter/material.dart';
import 'package:flutter_locales/flutter_locales.dart';

import '../global/global_vars.dart';

class AdminLocalizedText {
  final String en;
  final String es;
  final String he;

  const AdminLocalizedText({
    required this.en,
    required this.es,
    required this.he,
  });

  String resolveLang(BuildContext context) {
    final code = Locales.currentLocale(context)?.languageCode ?? 'en';
    switch (code) {
      case 'es':
        return es;
      case 'he':
        return he;
      default:
        return en;
    }
  }
}

class AdministrationMeta {
  final AdminLocalizedText label;
  final AdminLocalizedText tooltip;
  final AdminLocalizedText description;
  final String group;
  final int order;

  const AdministrationMeta({
    required this.label,
    required this.tooltip,
    required this.description,
    this.group = AdministrationMetadata.defaultGroupName,
    this.order = AdministrationMetadata.defaultGroupOrder,
  });
}

class AdministrationGroups {
  static const workflow = 'workflow';
  static const sync = 'sync_performance';
  static const customerDefaults = 'customer_defaults';
  static const printingMessaging = 'printing_messaging';
  static const inventoryVisibility = 'inventory_visibility';

  static const catalogPresentation = 'catalog_presentation';
  static const checkoutWorkflow = 'checkout_workflow';
  static const tableSeating = 'table_seating';
  static const tipsTaxes = 'tips_taxes';
  static const quickActions = 'quick_actions';
  static const scanningWeighing = 'scanning_weighing';
  static const promotionsUpsells = 'promotions_upsells';
  static const customerSelection = 'customer_selection';
  static const serviceChannels = 'service_channels';
  static const crmFollowups = 'crm_followups';
  static const afterSales = 'after_sales';

  static const fastTender = 'fast_tender_buttons';
  static const paymentTipsDiscounts = 'payment_tips_discounts';
  static const authorizationCompliance = 'authorization_compliance';

  static const openingControls = 'opening_controls';
  static const closingCompliance = 'closing_compliance';
  static const dayRollover = 'day_rollover';
  static const countingAccuracy = 'counting_accuracy';
  static const floatAmount = 'float_amount';

  static const primaryEntry = 'primary_entry_buttons';
  static const managementBackOffice = 'management_back_office';
  static const inventoryCounting = 'inventory_counting';
}

const Map<String, AdminLocalizedText> _groupLabels = {
  AdministrationGroups.workflow: AdminLocalizedText(
    en: 'Workflow & Navigation',
    es: 'Flujo y navegación',
    he: 'זרימת עבודה וניווט',
  ),
  AdministrationGroups.sync: AdminLocalizedText(
    en: 'Sync & Performance',
    es: 'Sincronización y rendimiento',
    he: 'סנכרון וביצועים',
  ),
  AdministrationGroups.customerDefaults: AdminLocalizedText(
    en: 'Customer Defaults',
    es: 'Valores predeterminados de cliente',
    he: 'ברירות מחדל ללקוחות',
  ),
  AdministrationGroups.printingMessaging: AdminLocalizedText(
    en: 'Printing & Messaging',
    es: 'Impresión y mensajes',
    he: 'הדפסה והודעות',
  ),
  AdministrationGroups.inventoryVisibility: AdminLocalizedText(
    en: 'Inventory Visibility',
    es: 'Visibilidad de inventario',
    he: 'חשיפת מלאי',
  ),
  AdministrationGroups.catalogPresentation: AdminLocalizedText(
    en: 'Catalog Presentation',
    es: 'Presentación del catálogo',
    he: 'תצוגת קטלוג',
  ),
  AdministrationGroups.checkoutWorkflow: AdminLocalizedText(
    en: 'Checkout Workflow',
    es: 'Flujo de cobro',
    he: 'זרימת תשלום',
  ),
  AdministrationGroups.tableSeating: AdminLocalizedText(
    en: 'Table & Seating Tools',
    es: 'Herramientas de mesas y asientos',
    he: 'כלי שולחנות והושבה',
  ),
  AdministrationGroups.tipsTaxes: AdminLocalizedText(
    en: 'Taxes & Tips',
    es: 'Impuestos y propinas',
    he: 'מסים וטיפים',
  ),
  AdministrationGroups.quickActions: AdminLocalizedText(
    en: 'Quick Actions',
    es: 'Acciones rápidas',
    he: 'פעולות מהירות',
  ),
  AdministrationGroups.scanningWeighing: AdminLocalizedText(
    en: 'Scanning & Weighing',
    es: 'Escaneo y pesaje',
    he: 'סריקה ומשקל',
  ),
  AdministrationGroups.promotionsUpsells: AdminLocalizedText(
    en: 'Promotions & Upsells',
    es: 'Promociones y ventas adicionales',
    he: 'מבצעים והצעות שדרוג',
  ),
  AdministrationGroups.customerSelection: AdminLocalizedText(
    en: 'Customer Selection',
    es: 'Selección de cliente',
    he: 'בחירת לקוח',
  ),
  AdministrationGroups.serviceChannels: AdminLocalizedText(
    en: 'Service Channels',
    es: 'Canales de servicio',
    he: 'ערוצי שירות',
  ),
  AdministrationGroups.crmFollowups: AdminLocalizedText(
    en: 'CRM & Follow-ups',
    es: 'CRM y seguimientos',
    he: 'ניהול לקוחות ומעקב',
  ),
  AdministrationGroups.afterSales: AdminLocalizedText(
    en: 'After-Sales',
    es: 'Postventa',
    he: 'אחרי המכירה',
  ),
  AdministrationGroups.fastTender: AdminLocalizedText(
    en: 'Fast Tender Buttons',
    es: 'Botones de pago rápido',
    he: 'כפתורי תשלום מהיר',
  ),
  AdministrationGroups.paymentTipsDiscounts: AdminLocalizedText(
    en: 'Tips & Discounts',
    es: 'Propinas y descuentos',
    he: 'טיפים והנחות',
  ),
  AdministrationGroups.authorizationCompliance: AdminLocalizedText(
    en: 'Authorization & Compliance',
    es: 'Autorización y cumplimiento',
    he: 'אימות וציות',
  ),
  AdministrationGroups.openingControls: AdminLocalizedText(
    en: 'Opening Controls',
    es: 'Controles de apertura',
    he: 'בקרות פתיחה',
  ),
  AdministrationGroups.closingCompliance: AdminLocalizedText(
    en: 'Closing Compliance',
    es: 'Cumplimiento de cierre',
    he: 'ציות בסגירה',
  ),
  AdministrationGroups.dayRollover: AdminLocalizedText(
    en: 'Day Rollover',
    es: 'Traslado de saldo',
    he: 'גלגול יום',
  ),
  AdministrationGroups.countingAccuracy: AdminLocalizedText(
    en: 'Counting Accuracy',
    es: 'Exactitud de conteo',
    he: 'דיוק בספירה',
  ),
  AdministrationGroups.floatAmount: AdminLocalizedText(
    en: 'Float Amount',
    es: 'Fondo inicial',
    he: 'סכום פתיחה',
  ),
  AdministrationGroups.primaryEntry: AdminLocalizedText(
    en: 'Primary Entry Buttons',
    es: 'Botones principales de entrada',
    he: 'כפתורי כניסה ראשיים',
  ),
  AdministrationGroups.managementBackOffice: AdminLocalizedText(
    en: 'Management & Back Office',
    es: 'Gestión y back office',
    he: 'ניהול ומשרד אחורי',
  ),
  AdministrationGroups.inventoryCounting: AdminLocalizedText(
    en: 'Inventory Counting',
    es: 'Conteo de inventario',
    he: 'ספירת מלאי',
  ),
  'other': AdminLocalizedText(
    en: 'Other Settings',
    es: 'Otros ajustes',
    he: 'הגדרות נוספות',
  ),
};

class AdministrationGroupOrder {
  static const workflow = 100;
  static const sync = 110;
  static const customerDefaults = 120;
  static const printingMessaging = 130;
  static const inventoryVisibility = 140;

  static const catalogPresentation = 200;
  static const checkoutWorkflow = 210;
  static const tableSeating = 220;
  static const tipsTaxes = 230;
  static const quickActions = 240;
  static const scanningWeighing = 250;
  static const promotionsUpsells = 260;
  static const customerSelection = 270;
  static const serviceChannels = 280;
  static const crmFollowups = 290;
  static const afterSales = 295;

  static const fastTender = 300;
  static const paymentTipsDiscounts = 310;
  static const authorizationCompliance = 320;

  static const openingControls = 400;
  static const closingCompliance = 410;
  static const dayRollover = 420;
  static const countingAccuracy = 430;
  static const floatAmount = 440;

  static const primaryEntry = 500;
  static const managementBackOffice = 510;
  static const inventoryCounting = 600;

  static const other = 900;
}

const Map<String, AdministrationMeta> _administrationMetadata = {
  checkoutAfterSaleKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Check out after sale',
      es: 'pago después de la venta',
      he: 'תשלום לאחר המכירה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Automatically Navigate the main menu once payment finishes.',
      es: 'Muestra automáticamente el menú principal cuando finaliza el pago.',
      he: 'מציג את התפריט הראשי מיד לאחר שהעסקה נסגרת.',
    ),
    description: AdminLocalizedText(
      en: 'Keep enabled in quick-service flows so cashiers can serve the next guest immediately.',
      es: 'Déjalo activo en flujos de servicio rápido para atender al siguiente cliente de inmediato.',
      he: 'מומלץ במסופים מהירים שבהם עוברים מיד ללקוח הבא.',
    ),
    group: AdministrationGroups.workflow,
    order: AdministrationGroupOrder.workflow,
  ),
  backToEntryScreenAfterSaleKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Back to entry screen after sale',
      es: 'Regresar a la pantalla de entrada tras la venta',
      he: 'חזרה למסך כניסה לאחר מכירה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Returns the POS to the start screen when the order closes.',
      es: 'Regresa el POS a la pantalla inicial al cerrar el pedido.',
      he: 'מחזיר את המסוף למסך הפתיחה לאחר סגירת הזמנה.',
    ),
    description: AdminLocalizedText(
      en: 'Pair with kiosk or express setups that require a clean slate after every sale.',
      es: 'Úsalo en kioscos o cajas exprés que necesitan una pantalla limpia tras cada venta.',
      he: 'מתאים לעמדות קיוסק או שירות מהיר הזקוקות למסך נקי אחרי כל עסקה.',
    ),
    group: AdministrationGroups.workflow,
    order: AdministrationGroupOrder.workflow,
  ),
  enableCustomerSelectionKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Require customer selection',
      es: 'Requerir selección de cliente',
      he: 'חובה לבחור לקוח',
    ),
    tooltip: AdminLocalizedText(
      en: 'Forces staff to attach a customer before checkout.',
      es: 'Obliga al personal a asociar un cliente antes de cobrar.',
      he: 'מחייב לשייך לקוח לפני סגירת עסקה.',
    ),
    description: AdminLocalizedText(
      en: 'Activate when loyalty tracking or invoicing depends on named customers.',
      es: 'Actívalo cuando la fidelización o la facturación dependen de clientes identificados.',
      he: 'הפעילו כאשר מעקב הנאמנות או החשבוניות תלויים בלקוח מזוהה.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  selectSalesManKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Select salesman',
      es: 'Seleccionar vendedor',
      he: 'בחירת איש מכירות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allow selecting a salesman on the sale.',
      es: 'Permite elegir un vendedor en la venta.',
      he: 'מאפשר לבחור איש מכירות בעסקה.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, staff can assign a salesman to the transaction.',
      es: 'Cuando está activado, el personal puede asignar un vendedor a la transacción.',
      he: 'כאשר מופעל, ניתן לשייך איש מכירות לעסקה.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  useUserAsSalesManKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Use user as salesman',
      es: 'Usar usuario como vendedor',
      he: 'שימוש במשתמש כאיש מכירות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Use the signed-in user as the salesman automatically.',
      es: 'Usa automáticamente al usuario conectado como vendedor.',
      he: 'משתמש במשתמש המחובר כאיש מכירות אוטומטית.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, the current user is treated as the salesman without extra selection.',
      es: 'Cuando está activado, el usuario actual se trata como vendedor sin selección adicional.',
      he: 'כאשר מופעל, המשתמש הנוכחי נחשב לאיש מכירות ללא בחירה נוספת.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  selectUserOnSaleKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Select user on sale',
      es: 'Seleccionar usuario en la venta',
      he: 'בחירת משתמש במכירה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Prompt to choose a user when completing a sale.',
      es: 'Solicita elegir un usuario al completar la venta.',
      he: 'מבקש לבחור משתמש בעת השלמת מכירה.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, the sale flow can require selecting which user performed the sale.',
      es: 'Cuando está activado, el flujo de venta puede exigir elegir qué usuario realizó la venta.',
      he: 'כאשר מופעל, זרימת המכירה יכולה לדרוש בחירת משתמש שביצע את המכירה.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  customerNameAtNewOrderKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Prompt for customer name',
      es: 'Solicitar nombre del cliente',
      he: 'בקשת שם לקוח',
    ),
    tooltip: AdminLocalizedText(
        en: 'Enables user to choose or create a new customer when starting a new order.',
        es: 'Permite al usuario elegir o crear un nuevo cliente al iniciar un nuevo pedido.',
        he: 'מאפשר למשתמש לבחור או ליצור לקוח חדש בעת התחלת הזמנה חדשה'),
    description: AdminLocalizedText(
      en: 'Ideal for coffee shops or pickup counters to label orders.',
      es: 'Ideal para cafeterías o mostradores con pedidos para llevar.',
      he: 'מתאים לבתי קפה או עמדות איסוף לתיוג הזמנות.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  showCustomerSelectionMethodeKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show customer selection method',
      es: 'Mostrar método de selección de cliente',
      he: 'הצגת שיטת בחירת לקוח',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls how customers are selected during order creation.',
      es: 'Controla cómo se seleccionan los clientes al crear pedidos.',
      he: 'שולט באופן בחירת לקוחות בעת יצירת הזמנה.',
    ),
    description: AdminLocalizedText(
      en: 'Configure the customer selection interface and workflow.',
      es: 'Configura la interfaz y el flujo de selección de clientes.',
      he: 'הגדרת ממשק וזרימת בחירת לקוחות.',
    ),
    group: AdministrationGroups.customerSelection,
    order: AdministrationGroupOrder.customerSelection,
  ),
  localPrinterOrApiPrinterKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Print using local device',
      es: 'Imprimir con dispositivo local',
      he: 'הדפסה במכשיר מקומי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Switch between direct USB printing and API/cloud printing.',
      es: 'Permite alternar entre impresión USB directa e impresión por API/nube.',
      he: 'מעבר בין הדפסה מקומית ישירה לבין הדפסה דרך ה-API/ענן.',
    ),
    description: AdminLocalizedText(
      en: 'Disable if all receipt jobs should run through the cloud printing service.',
      es: 'Desactívalo si deseas que todas las impresiones pasen por el servicio en la nube.',
      he: 'כבה אם כל הקבלות צריכות להישלח דרך שירות ההדפסה בענן.',
    ),
    group: AdministrationGroups.printingMessaging,
    order: AdministrationGroupOrder.printingMessaging,
  ),
  bussinessThankMessageKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Thank-you message',
      es: 'Mensaje de agradecimiento',
      he: 'הודיית תודה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Appears at the bottom of printed receipts.',
      es: 'Aparece al final de los recibos impresos.',
      he: 'מופיע בתחתית הקבלה המודפסת.',
    ),
    description: AdminLocalizedText(
      en: 'Add loyalty reminders, promos, or contact info to every receipt.',
      es: 'Añade recordatorios de fidelización, promos o datos de contacto en cada recibo.',
      he: 'הכניסו מסרים שיווקיים או פרטי קשר בכל קבלה.',
    ),
    group: AdministrationGroups.printingMessaging,
    order: AdministrationGroupOrder.printingMessaging,
  ),
  showInventoryBalanceKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show inventory balance',
      es: 'Mostrar inventario disponible',
      he: 'הצגת מלאי זמין',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays current stock next to each product.',
      es: 'Muestra el stock actual junto a cada producto.',
      he: 'מציג את מצב המלאי הנוכחי לצד המוצר.',
    ),
    description: AdminLocalizedText(
      en: 'Retail, wholesale, and pharmacy concepts benefit from quick stock visibility.',
      es: 'Retail, mayoristas y farmacias se benefician de ver el stock rápidamente.',
      he: 'חנויות, סיטונאות ובתי מרקחת נהנים מהצגת מלאי מיידית.',
    ),
    group: AdministrationGroups.inventoryVisibility,
    order: AdministrationGroupOrder.inventoryVisibility,
  ),
  showTablesOnOrderScreenKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show tables on order screen',
      es: 'Mostrar mesas en la pantalla de pedidos',
      he: 'הצגת שולחנות במסך ההזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays the floor tables while opening a new order.',
      es: 'Muestra las mesas del salón al abrir un nuevo pedido.',
      he: 'מציג שולחנות רצפה בעת פתיחת הזמנה חדשה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for dine-in or waiter workflows so your staff can choose a table before adding items.',
      es: 'Actívelo en flujos de salón para que el personal pueda elegir una mesa antes de agregar artículos.',
      he: 'הפעילו למסעדות כדי שהצוות יוכל לבחור שולחן לפני הוספת פריטים להזמנה.',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  posPrintToKitchenAfterBillKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Print to kitchen after close an order',
      es: 'Imprimir en cocina al cerrar el pedido',
      he: 'הדפסה למטבח לאחר סגירת ההזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Sends the order to the kitchen printer once the order is closed.',
      es: 'Envía el pedido a la impresora de cocina cuando se cierra el pedido.',
      he: 'שולח את ההזמנה למדפסת המטבח לאחר סגירת ההזמנה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable to delay kitchen tickets until checkout instead of printing on each item.',
      es: 'Actívelo para retrasar los tickets de cocina hasta el cobro en lugar de imprimir por cada artículo.',
      he: 'הפעילו כדי לעכב את שליחת ההזמנה למטבח עד לסגירה במקום הדפסה לכל פריט.',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  'tableInfoShowTotalOrder': AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show total order on table info',
      es: 'Mostrar total del pedido en la información de la mesa',
      he: 'הצג סך ההזמנה בפרטי השולחן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Display the total order amount on the detailed table info.',
      es: 'Muestra el monto total del pedido en la información detallada de la mesa.',
      he: 'מציג את סך ההזמנה בפרטי השולחן',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, staff can quickly see the total order amount without opening the order.',
      es: 'Cuando está activado, el personal puede ver el monto total del pedido sin abrirlo.',
      he: 'כאשר מופעל, הצוות יכול לראות את סך ההזמנה במהירות מבלי לפתוח את ההזמנה',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  'tableInfoShowTimeBusy': AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show time busy on table info',
      es: 'Mostrar tiempo ocupado en la información de la mesa',
      he: 'הצג זמן שימוש בפרטי השולחן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Display how long the table has been busy in minutes.',
      es: 'Muestra cuántos minutos la mesa ha estado ocupada.',
      he: 'מציג כמה דקות השולחן תפוס',
    ),
    description: AdminLocalizedText(
      en: 'Helps staff monitor how long tables have been occupied.',
      es: 'Ayuda al personal a controlar cuánto tiempo han estado ocupadas las mesas.',
      he: 'מסייע לצוות לעקוב אחר זמן שימוש בשולחנות',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  'tableInfoShowCustomerName': AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show customer name on table info',
      es: 'Mostrar nombre del cliente en la información de la mesa',
      he: 'הצג שם לקוח בפרטי השולחן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Display the customer name associated with the table.',
      es: 'Muestra el nombre del cliente asociado a la mesa.',
      he: 'מציג את שם הלקוח המשויך לשולחן',
    ),
    description: AdminLocalizedText(
      en: 'Quickly see which customer is at each table.',
      es: 'Ver rápidamente qué cliente está en cada mesa.',
      he: 'ראה במהירות איזה לקוח נמצא בכל שולחן',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  'tableInfoShowWaiterName': AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show waiter name on table info',
      es: 'Mostrar nombre del camarero en la información de la mesa',
      he: 'הצג שם מלצר בפרטי השולחן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Display the waiter name assigned to the table.',
      es: 'Muestra el nombre del camarero asignado a la mesa.',
      he: 'מציג את שם המלצר שהוקצה לשולחן',
    ),
    description: AdminLocalizedText(
      en: 'Quickly see which waiter is responsible for each table.',
      es: 'Ver rápidamente qué camarero es responsable de cada mesa.',
      he: 'ראה במהירות איזה מלצר אחראי על כל שולחן',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  'tableInfoShowGuestQuantity': AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show guest quantity on table info',
      es: 'Mostrar cantidad de invitados en la información de la mesa',
      he: 'הצג מספר אורחים בפרטי השולחן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Display how many guests are at the table.',
      es: 'Muestra cuántos invitados hay en la mesa.',
      he: 'מציג כמה אורחים נמצאים בשולחן',
    ),
    description: AdminLocalizedText(
      en: 'Quickly see the number of guests at each table.',
      es: 'Ver rápidamente el número de invitados en cada mesa.',
      he: 'ראה במהירות את מספר האורחים בכל שולחן',
    ),
    group: AdministrationGroups.tableSeating,
    order: AdministrationGroupOrder.tableSeating,
  ),
  posMenuMoveHomeKey: AdministrationMeta(
    label: AdminLocalizedText(
        en: 'Pos Menu Move home',
        es: 'menú POS mover al inicio',
        he: 'העברת תפריט ה-POS לדף הבית'),
    tooltip: AdminLocalizedText(
      en: 'Keeps the product categories anchored to the first page.',
      es: 'Mantiene las categorías de productos ancladas a la primera página.',
      he: 'משאיר את קטגוריות המוצרים בעמוד הראשון.',
    ),
    description: AdminLocalizedText(
      en: 'Useful for restaurants and fast service so the grid automatically jump back to the top of category tree after every order.',
      es: 'Útil en restaurantes y servicio rápido para que la cuadrícula vuelva a la parte superior después de cada pedido.',
      he: 'מתאים למסעדות ושירות מהיר כך שהרשימה תחזור לראש העמוד לאחר כל הזמנה.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  enableMultiTabsOrderKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable multiple order tabs',
      es: 'Habilitar múltiples pestañas de pedido',
      he: 'הפעלת מספר לשוניות הזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows working with several orders in separate tabs at the same time.',
      es: 'Permite trabajar con varios pedidos en pestañas separadas al mismo tiempo.',
      he: 'מאפשר לעבוד עם כמה הזמנות במקביל בלשוניות נפרדות.',
    ),
    description: AdminLocalizedText(
      en: 'Turn this on if your workflow requires juggling many open orders or tables at once. '
          'Keep it off for simpler setups with one active order per device.',
      es: 'Actívalo si tu flujo requiere gestionar varios pedidos abiertos al mismo tiempo. '
          'Déjalo desactivado en cajas sencillas con un solo pedido activo por dispositivo.',
      he: 'הפעילו כאשר צריך לנהל כמה הזמנות פתוחות במקביל. השאירו כבוי בעמדות פשוטות עם הזמנה אחת פעילה.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  posProductMenuasGridKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Display products as grid',
      es: 'Mostrar productos en cuadrícula',
      he: 'הצגת מוצרים בגריד',
    ),
    tooltip: AdminLocalizedText(
      en: 'Shows large product tiles instead of a compact list.',
      es: 'Muestra botones de producto grandes en lugar de una lista compacta.',
      he: 'מציג אריחי מוצרים גדולים במקום רשימה צפופה.',
    ),
    description: AdminLocalizedText(
      en: 'Ideal for quick-service concepts and touch-first layouts.',
      es: 'Ideal para conceptos de servicio rápido y diseños táctiles.',
      he: 'מעולה לשירות מהיר ולממשקי מגע.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  showProductsAndCategoriesHorizontalKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show products and categories horizontal',
      es: 'Mostrar productos y categorías en horizontal',
      he: 'הצגת מוצרים וקטגוריות באופקי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Layout categories and products in a horizontal arrangement.',
      es: 'Dispone categorías y productos en disposición horizontal.',
      he: 'מציג קטגוריות ומוצרים במבנה אופקי.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, the order screen uses a horizontal layout for both categories and products.',
      es: 'Cuando está activado, la pantalla de pedidos usa diseño horizontal para categorías y productos.',
      he: 'כאשר מופעל, מסך ההזמנה משתמש במבנה אופקי לקטגוריות ולמוצרים.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  showModifierAsGridKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show modifiers as grid',
      es: 'Mostrar modificadores en cuadrícula',
      he: 'הצגת תוספות בגריד',
    ),
    tooltip: AdminLocalizedText(
      en: 'Presents modifiers as large touch-friendly buttons.',
      es: 'Presenta los modificadores como botones grandes y táctiles.',
      he: 'מציג את התוספות ככפתורים גדולים ונוחים למגע.',
    ),
    description: AdminLocalizedText(
      en: 'Helps staff quickly add toppings, extras, or cooking instructions.',
      es: 'Ayuda al personal a añadir rápidamente toppings, extras o instrucciones.',
      he: 'מסייע להוסיף במהירות תוספות או הנחיות הכנה.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  showMatrixAsGridKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show matrix options as grid',
      es: 'Mostrar matrices como cuadrícula',
      he: 'הצגת פריטי מטריצה בגריד',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays size/color matrices with touchable cells.',
      es: 'Muestra matrices de talla/color con celdas táctiles.',
      he: 'מציג קומבינציות של מידה/צבע כתאים נוחים למגע.',
    ),
    description: AdminLocalizedText(
      en: 'Perfect for fashion retailers and any item with variant combinations.',
      es: 'Perfecto para moda o artículos con combinaciones de variantes.',
      he: 'מעולה לקמעונאות אופנה או מוצרים עם וריאנטים רבים.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  posUseDoubleMenuKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable double menu layout',
      es: 'Activar menú doble',
      he: 'הפעלת תפריט כפול',
    ),
    tooltip: AdminLocalizedText(
      en: 'Shows categories and products side by side.',
      es: 'Muestra categorías y productos una al lado de otra.',
      he: 'מציג קטגוריות ומוצרים זה לצד זה.',
    ),
    description: AdminLocalizedText(
      en: 'Ideal for table-service layouts where servers need to browse categories and select items without switching views.',
      es: 'Ideal para mesas porque permite navegar por categorías y productos sin cambiar de vista.',
      he: 'מתאים לשירות שולחני כדי לאפשר בחירת קטגוריות ומוצרים בו זמנית.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  showNumpadEveryWhereKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show keypad on every field',
      es: 'Mostrar teclado numérico en todos los campos',
      he: 'הצגת לוח מקשים בכל שדה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Provides a numeric keypad wherever quantities are entered.',
      es: 'Proporciona un teclado numérico donde se ingresan cantidades.',
      he: 'מציג מקלדת מספרית בכל מקום שבו מזינים כמויות.',
    ),
    description: AdminLocalizedText(
      en: 'Useful for touch devices so staff never needs a physical keyboard.',
      es: 'Útil en dispositivos táctiles para evitar depender de un teclado físico.',
      he: 'מועיל במסכים נוגעים כך שלא צריך מקלדת חיצונית.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  dragAndDropProductKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable drag and drop products',
      es: 'Habilitar arrastrar y soltar productos',
      he: 'הפעלת גרירה ושחרור של מוצרים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows dragging products into the order list instead of tapping.',
      es: 'Permite arrastrar productos a la lista de pedido en lugar de pulsar.',
      he: 'מאפשר לגרור מוצרים לרשימת ההזמנה במקום להקיש.',
    ),
    description: AdminLocalizedText(
      en: 'Keeps power users fast on large touchscreens and kiosks.',
      es: 'Mantiene ágiles a los usuarios avanzados en pantallas grandes y kioscos.',
      he: 'שומר על מהירות עבודה במכשירי מגע גדולים ובקיוסקים.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  defaultTipPercentageKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Default tip percentage',
      es: 'Porcentaje de propina predeterminado',
      he: 'אחוז טיפ ברירת מחדל',
    ),
    tooltip: AdminLocalizedText(
      en: 'Tip pre-filled on the payment screen.',
      es: 'Propina que se rellena automáticamente en el cobro.',
      he: 'גובה הטיפ שמוקלד מראש במסך התשלום.',
    ),
    description: AdminLocalizedText(
      en: 'Set the tip suggestion that appears automatically for staff. They can still change it during checkout.',
      es: 'Define la sugerencia de propina que aparece automáticamente; el personal puede modificarla en el cobro.',
      he: 'קובע את שיעור הטיפ המוצע אוטומטית, שניתן לשנות בעת הסליקה.',
    ),
    group: AdministrationGroups.tipsTaxes,
    order: AdministrationGroupOrder.tipsTaxes,
  ),
  tipCalculationBeforeTaxesKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Calculate tip before taxes',
      es: 'Calcular propina antes de los impuestos',
      he: 'חישוב טיפ לפני מסים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Applies the tip to the subtotal instead of the total with tax.',
      es: 'Aplica la propina sobre el subtotal en lugar del total con impuestos.',
      he: 'מחשב את הטיפ לפי הסכום לפני המסים.',
    ),
    description: AdminLocalizedText(
      en: 'Enable when your jurisdiction requires tipping on pre-tax amounts.',
      es: 'Actívelo si la normativa local exige calcular la propina sobre el subtotal.',
      he: 'הפעילו לפי חוקים מקומיים המחייבים לחשב טיפ לפני הוספת המס.',
    ),
    group: AdministrationGroups.tipsTaxes,
    order: AdministrationGroupOrder.tipsTaxes,
  ),
  showTaxKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show tax breakdown',
      es: 'Mostrar desglose de impuestos',
      he: 'הצגת פירוט מס',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays tax lines on the POS and receipts.',
      es: 'Muestra las líneas de impuestos en el POS y en el recibo.',
      he: 'מציג שורות מס במסוף ובקבלה.',
    ),
    description: AdminLocalizedText(
      en: 'Essential for markets where customers expect to see tax lines separately.',
      es: 'Esencial en mercados donde el cliente espera ver el impuesto detallado.',
      he: 'חיוני בשווקים שבהם הלקוחות מצפים לראות את המס מפורט בנפרד.',
    ),
    group: AdministrationGroups.tipsTaxes,
    order: AdministrationGroupOrder.tipsTaxes,
  ),
  showMenuButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show menu button',
      es: 'Mostrar botón de menú',
      he: 'הצגת כפתור תפריט',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a shortcut to browse the full product menu.',
      es: 'Agrega un acceso directo para navegar por el menú completo.',
      he: 'מוסיף קיצור לפתיחת כל תפריט המוצרים.',
    ),
    description: AdminLocalizedText(
      en: 'Recommended for restaurants and fast food where staff need quick access to the menu overview.',
      es: 'Recomendado en restaurantes y comida rápida para acceder rápidamente al catálogo completo.',
      he: 'מומלץ למסעדות ומזון מהיר כדי לאפשר גישה מהירה לכל התפריט.',
    ),
    group: AdministrationGroups.serviceChannels,
    order: AdministrationGroupOrder.serviceChannels,
  ),
  showDineInButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show dine-in button',
      es: 'Mostrar botón de comer en local',
      he: 'הצגת כפתור אכילה במקום',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a shortcut to start dine-in (table) orders from the entry screen.',
      es: 'Agrega un acceso directo para iniciar pedidos en mesa desde la pantalla inicial.',
      he: 'מוסיף קיצור לפתיחת הזמנות לשבת במקום ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for restaurants and waiter workflows that seat guests at tables. When off, the dine-in order type is also hidden on the order screen.',
      es: 'Actívelo en restaurantes y flujos de camarero que sientan a los clientes en mesas. Si está desactivado, el tipo de pedido en mesa también se oculta en la pantalla de pedidos.',
      he: 'הפעילו למסעדות ולשירות מלצרים שמושיבים אורחים בשולחנות. כאשר כבוי, סוג ההזמנה לשבת במקום מוסתר גם במסך ההזמנה.',
    ),
    group: AdministrationGroups.serviceChannels,
    order: AdministrationGroupOrder.serviceChannels,
  ),
  showDeliveryButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show delivery button',
      es: 'Mostrar botón de delivery',
      he: 'הצגת כפתור משלוחים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Creates delivery orders from the entry screen.',
      es: 'Permite crear pedidos de entrega desde la pantalla inicial.',
      he: 'מאפשר לפתוח הזמנות משלוח ישירות ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable if you offer delivery so cashiers can start that workflow without extra taps.',
      es: 'Actívelo si ofrece repartos para iniciar el flujo sin pasos adicionales.',
      he: 'הפעילו אם מוצע שירות משלוחים כדי להתחיל את הזרימה ללא הקשות נוספות.',
    ),
    group: AdministrationGroups.serviceChannels,
    order: AdministrationGroupOrder.serviceChannels,
  ),
  showPickUpButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show pick-up button',
      es: 'Mostrar botón de recogida',
      he: 'הצגת כפתור איסוף',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a shortcut for takeout or click & collect orders.',
      es: 'Agrega un acceso directo para pedidos para llevar o recoger.',
      he: 'מוסיף קיצור להזמנות איסוף וטייק אווי.',
    ),
    description: AdminLocalizedText(
      en: 'Turn on for businesses that prepare orders ahead for customers to pick up.',
      es: 'Útil para negocios que preparan pedidos para recoger en tienda.',
      he: 'מתאים לעסקים שמכינים הזמנות מראש לאיסוף עצמי.',
    ),
    group: AdministrationGroups.serviceChannels,
    order: AdministrationGroupOrder.serviceChannels,
  ),
  orderUsingCartKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable shopping cart flow',
      es: 'Activar flujo de carrito',
      he: 'הפעלת זרימת עגלת קניות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Keeps a cart summary visible while scanning or browsing.',
      es: 'Mantiene un resumen del carrito mientras se escanea o navega.',
      he: 'מציג סיכום עגלה בזמן סריקה או גלילה.',
    ),
    description: AdminLocalizedText(
      en: 'Great for retail concepts where staff scan many items and review totals before checkout.',
      es: 'Ideal para retail donde se escanean varios artículos antes del cobro.',
      he: 'מעולה לחנויות קמעונאיות שבהן סורקים פריטים רבים לפני התשלום.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  enableBarcodeScanningTextBoxKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable barcode text box',
      es: 'Activar cuadro de código de barras',
      he: 'הפעלת תיבת סריקת ברקוד',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a persistent input field for scanners.',
      es: 'Agrega un campo de entrada permanente para escáneres.',
      he: 'מוסיף שדה הזנה קבוע לקוראי ברקוד.',
    ),
    description: AdminLocalizedText(
      en: 'Essential for supermarkets, retail, or pharmacy workflows that scan items continuously.',
      es: 'Esencial en supermercados, retail y farmacias con escaneo continuo.',
      he: 'חיוני בסופרים, חנויות ובתי מרקחת שעובדים בסריקה רציפה.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  defaultGenericProductBarcodeKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Default generic product barcode',
      es: 'Código de barras predeterminado para productos genéricos',
      he: 'ברקוד ברירת מחדל למוצר גנרי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Sets the default barcode value for generic products without a specific barcode.',
      es: 'Establece el valor de código de barras predeterminado para productos genéricos sin código específico.',
      he: 'מגדיר את ערך הברקוד ברירת המחדל למוצרים גנריים ללא ברקוד ספציפי.',
    ),
    description: AdminLocalizedText(
      en: 'When creating generic products or items without barcodes, this value will be used as the default. Useful for quick product entry and inventory management.',
      es: 'Al crear productos genéricos o artículos sin códigos de barras, se usará este valor como predeterminado. Útil para entrada rápida de productos y gestión de inventario.',
      he: 'בעת יצירת מוצרים גנריים או פריטים ללא ברקודים, ערך זה ישמש כברירת מחדל. שימושי להזנת מוצרים מהירה וניהול מלאי.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  showScaleKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable weight scale',
      es: 'Activar balanza',
      he: 'הפעלת משקל',
    ),
    tooltip: AdminLocalizedText(
      en: 'Shows weight capture buttons for integrated scales.',
      es: 'Muestra botones de captura de peso para balanzas integradas.',
      he: 'מציג כפתורי משקל עבור מאזניים משולבים.',
    ),
    description: AdminLocalizedText(
      en: 'Turn on for grocery or produce counters that weigh items during checkout.',
      es: 'Actívelo en abarrotes o fruterías que pesan productos en caja.',
      he: 'הפעילו למכולות או דוכני ירקות השוקלים מוצרים בקופה.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  posWeightValidationKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Validate weight variance',
      es: 'Validar variación de peso',
      he: 'בדיקת סטיית משקל',
    ),
    tooltip: AdminLocalizedText(
      en: 'Warns when the captured weight deviates from the expected range.',
      es: 'Advierte cuando el peso capturado se desvía del rango esperado.',
      he: 'מזהיר כאשר המשקל שנמדד חורג מהטווח המותר.',
    ),
    description: AdminLocalizedText(
      en: 'Pairs with scales to prevent loss from incorrect measurements.',
      es: 'Trabaja con balanzas para evitar pérdidas por pesajes incorrectos.',
      he: 'עוזר להגן מפני מדידות שגויות במאזניים.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  showModifiersWithPriceKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show modifier prices',
      es: 'Mostrar precios de modificadores',
      he: 'הצגת מחיר תוספות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays the price impact next to each modifier option.',
      es: 'Muestra el impacto de precio junto a cada modificador.',
      he: 'מציג את השפעת המחיר ליד כל תוספת.',
    ),
    description: AdminLocalizedText(
      en: 'Enable when guests need to understand the cost of upsells and add-ons.',
      es: 'Actívelo cuando los clientes deban ver el costo de extras y aumentos.',
      he: 'הפעילו כאשר הלקוחות צריכים לראות את עלות התוספות.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  buttonFastPaymentCashKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Fast payment: cash',
      es: 'Pago rápido: efectivo',
      he: 'תשלום מהיר: מזומן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a one-tap cash tender button.',
      es: 'Agrega un botón de cobro en efectivo con un toque.',
      he: 'מוסיף כפתור תשלום במזומן בלחיצה אחת.',
    ),
    description: AdminLocalizedText(
      en: 'Great for quick-service and retail to speed up checkout with exact cash orders.',
      es: 'Ideal en servicio rápido y retail para acelerar cobros en efectivo exacto.',
      he: 'מעולה לשירות מהיר וקמעונאי לקיצור זמן הסליקה במזומן.',
    ),
    group: AdministrationGroups.fastTender,
    order: AdministrationGroupOrder.fastTender,
  ),
  buttonFastPaymentCreditCardKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Fast payment: credit card',
      es: 'Pago rápido: tarjeta',
      he: 'תשלום מהיר: כרטיס אשראי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a one-tap card payment button.',
      es: 'Agrega un botón de cobro con tarjeta en un toque.',
      he: 'מוסיף כפתור תשלום בכרטיס בלחיצה אחת.',
    ),
    description: AdminLocalizedText(
      en: 'Pair with integrated terminals so staff can close card sales instantly.',
      es: 'Combínelo con terminales integrados para cerrar ventas con tarjeta al instante.',
      he: 'עובד היטב עם מסופים משולבים כדי להשלים עסקאות אשראי מיד.',
    ),
    group: AdministrationGroups.fastTender,
    order: AdministrationGroupOrder.fastTender,
  ),
  showHoldOrderButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show hold order button',
      es: 'Mostrar botón mantener pedido',
      he: 'הצגת כפתור השהיית הזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows saving an order to resume later.',
      es: 'Permite guardar un pedido para retomarlo después.',
      he: 'מאפשר לשמור הזמנה ולהמשיך מאוחר יותר.',
    ),
    description: AdminLocalizedText(
      en: 'Essential for retail and wholesale when customers leave the counter temporarily.',
      es: 'Esencial en retail y mayoristas cuando el cliente se aleja momentáneamente.',
      he: 'חיוני לקמעונאות וסיטונאות כאשר הלקוח עוזב את העמדה לזמן קצר.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),
  showQuoteOrderButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show quote button',
      es: 'Mostrar botón de cotización',
      he: 'הצגת כפתור הצעת מחיר',
    ),
    tooltip: AdminLocalizedText(
      en: 'Creates non-binding quotes instead of live orders.',
      es: 'Crea cotizaciones sin comprometer el stock.',
      he: 'יוצר הצעות מחיר במקום הזמנות בפועל.',
    ),
    description: AdminLocalizedText(
      en: 'Activate for B2B, services, or custom orders where quotes are sent before charging.',
      es: 'Actívelo en B2B, servicios o pedidos a medida donde se envía cotización previa.',
      he: 'הפעילו לעסקים, שירותים או הזמנות מותאמות אישית הדורשות הצעת מחיר לפני חיוב.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),
  showFavoriteProductsButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show favorites button',
      es: 'Mostrar botón de favoritos',
      he: 'הצגת כפתור מועדפים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Gives quick access to top-selling items.',
      es: 'Proporciona acceso rápido a los artículos más vendidos.',
      he: 'מספק גישה מהירה לפריטים הנמכרים ביותר.',
    ),
    description: AdminLocalizedText(
      en: 'Useful for fast food and boutiques to reduce scrolling during busy periods.',
      es: 'Útil en comida rápida y boutiques para reducir el desplazamiento en horas pico.',
      he: 'מועיל במזון מהיר ובבוטיקים לקיצור זמן חיפוש בשעות עומס.',
    ),
    group: AdministrationGroups.promotionsUpsells,
    order: AdministrationGroupOrder.promotionsUpsells,
  ),
  showAddSurchargeButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show surcharge button',
      es: 'Mostrar botón de recargo',
      he: 'הצגת כפתור תוספת חיוב',
    ),
    tooltip: AdminLocalizedText(
      en: 'Lets staff add manual fees or surcharges.',
      es: 'Permite agregar comisiones o recargos manuales.',
      he: 'מאפשר להוסיף חיובים או עמלות ידניות.',
    ),
    description: AdminLocalizedText(
      en: 'Enable when you frequently add packaging fees, rush charges, or other service adjustments.',
      es: 'Actívelo cuando se agregan cargos de empaque, urgencia u otros ajustes.',
      he: 'הפעילו כאשר מוסיפים לעיתים קרובות דמי אריזה, תוספות דחופות או התאמות שירות.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),
  showLeadsButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show leads button',
      es: 'Mostrar botón de prospectos',
      he: 'הצגת כפתור לידים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Opens the lead management module.',
      es: 'Abre el módulo de gestión de prospectos.',
      he: 'פותח את מודול ניהול הלידים.',
    ),
    description: AdminLocalizedText(
      en: 'Great for services, jobber, and negotiate profiles that track potential customers.',
      es: 'Ideal para servicios, jobber y negociación donde se siguen clientes potenciales.',
      he: 'מעולה לעסקים ושירותים העוקבים אחר לקוחות פוטנציאליים.',
    ),
    group: AdministrationGroups.crmFollowups,
    order: AdministrationGroupOrder.crmFollowups,
  ),
  showTasksButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show tasks button',
      es: 'Mostrar botón de tareas',
      he: 'הצגת כפתור משימות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays assigned staff tasks.',
      es: 'Muestra las tareas asignadas al personal.',
      he: 'מציג משימות שהוקצו לצוות.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for beauty salons and service businesses that operate with task lists.',
      es: 'Actívelo en salones y negocios de servicio que usan listas de tareas.',
      he: 'הפעילו למכוני יופי ועסקי שירות הפועלים עם רשימות משימות.',
    ),
    group: AdministrationGroups.crmFollowups,
    order: AdministrationGroupOrder.crmFollowups,
  ),
  showRemindersButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show reminders button',
      es: 'Mostrar botón de recordatorios',
      he: 'הצגת כפתור תזכורות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Keeps follow-up reminders visible to staff.',
      es: 'Mantiene visibles los recordatorios para el personal.',
      he: 'שומר תזכורות מעקב מול הצוות.',
    ),
    description: AdminLocalizedText(
      en: 'Use when appointments or follow-ups are part of the workflow.',
      es: 'Úselo cuando las citas o seguimientos formen parte del flujo.',
      he: 'מומלץ כאשר קיימים פגישות ותזכורות כחלק מהעבודה.',
    ),
    group: AdministrationGroups.crmFollowups,
    order: AdministrationGroupOrder.crmFollowups,
  ),
  showRefundButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show refund button',
      es: 'Mostrar botón de devolución',
      he: 'הצגת כפתור החזר',
    ),
    tooltip: AdminLocalizedText(
      en: 'Creates refund tickets from the entry screen.',
      es: 'Permite crear devoluciones desde la pantalla principal.',
      he: 'מאפשר לפתוח החזרות ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for retail, pharmacy, or wholesale where returns are common.',
      es: 'Actívelo en retail, farmacias o mayoristas con devoluciones frecuentes.',
      he: 'הפעילו בקמעונאות, בתי מרקחת וסיטונאות עם החזרות תדירות.',
    ),
    group: AdministrationGroups.afterSales,
    order: AdministrationGroupOrder.afterSales,
  ),
  productInfoIntervalSecondsKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Product info refresh interval',
      es: 'Intervalo de actualización de productos',
      he: 'מרווח רענון מידע על מוצרים',
    ),
    tooltip: AdminLocalizedText(
      en: 'How often the POS refreshes product details.',
      es: 'Cada cuánto el POS refresca los detalles de productos.',
      he: 'תדירות רענון נתוני המוצרים במסוף.',
    ),
    description: AdminLocalizedText(
      en: 'Shorter intervals keep prices fresher; longer intervals save bandwidth.',
      es: 'Intervalos cortos mantienen precios actualizados; intervalos largos ahorran ancho de banda.',
      he: 'מרווח קצר שומר על מחירים עדכניים; ארוך חוסך תעבורת רשת.',
    ),
  ),
  cacheTimerResetKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Cache reset timer',
      es: 'Temporizador de reinicio del caché',
      he: 'טיימר רענון מטמון',
    ),
    tooltip: AdminLocalizedText(
      en: 'Defines when local caches are invalidated.',
      es: 'Define cuándo se invalida el caché local.',
      he: 'מגדיר מתי לרענן את המטמון המקומי.',
    ),
    description: AdminLocalizedText(
      en: 'Lower values ensure fresher data, higher values reduce API calls.',
      es: 'Valores bajos aseguran datos frescos; altos reducen llamadas API.',
      he: 'ערכים נמוכים מעדכנים יותר, גבוהים מפחיתים קריאות API.',
    ),
    group: AdministrationGroups.sync,
    order: AdministrationGroupOrder.sync,
  ),
  enableCacheLocalKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable local cache',
      es: 'Habilitar caché local',
      he: 'הפעלת מטמון מקומי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Stores data locally for faster access and offline support.',
      es: 'Almacena datos localmente para acceso rápido y soporte offline.',
      he: 'שומר נתונים מקומית לגישה מהירה ותמיכה במצב לא מקוון.',
    ),
    description: AdminLocalizedText(
      en: 'Disable only if you need real-time data and can tolerate slower performance.',
      es: 'Desactívalo solo si necesitas datos en tiempo real y puedes tolerar un rendimiento más lento.',
      he: 'כבו רק אם אתם זקוקים לנתונים בזמן אמת ויכולים לסבול ביצועים איטיים יותר.',
    ),
    group: AdministrationGroups.sync,
    order: AdministrationGroupOrder.sync,
  ),
  defaultCustomerAsCompanyKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Default customer is company',
      es: 'Cliente predeterminado como empresa',
      he: 'ברירת מחדל: לקוח עסקי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Automatically attaches company profiles to new orders.',
      es: 'Asocia automáticamente perfiles de empresa a nuevos pedidos.',
      he: 'משייך אוטומטית חשבון עסק להזמנות חדשות.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for B2B workflows where most sales belong to business accounts.',
      es: 'Activa en flujos B2B donde la mayoría de ventas son a empresas.',
      he: 'מומלץ לעסקים העובדים בעיקר מול לקוחות עסקיים.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  enableAnimationsKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable animations',
      es: 'Habilitar animaciones',
      he: 'הפעלת אנימציות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls UI transition effects.',
      es: 'Controla los efectos de transición de la interfaz.',
      he: 'שולט באנימציות מעבר בממשק.',
    ),
    description: AdminLocalizedText(
      en: 'Disable on low-powered hardware to keep the interface fast.',
      es: 'Desactívalas en hardware limitado para mantener la interfaz ágil.',
      he: 'כבה מכשירים חלשים כדי לשמור על ביצועים.',
    ),
    group: AdministrationGroups.sync,
    order: AdministrationGroupOrder.sync,
  ),
  popupPromotionsKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show promotion pop-ups',
      es: 'Mostrar pop-ups de promociones',
      he: 'הצגת פופ-אפים של מבצעים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Notifies staff when items qualify for promotions.',
      es: 'Notifica al personal cuando los artículos aplican a promociones.',
      he: 'מתרה בצוות כשהפריטים עומדים במבצעים.',
    ),
    description: AdminLocalizedText(
      en: 'Great for upselling; disable if it disrupts your checkout rhythm.',
      es: 'Ideal para upselling; desactívalo si interrumpe el flujo de cobro.',
      he: 'מעולה לעידוד מכירה נוספת; ניתן לכבות אם זה מפריע לזרימה.',
    ),
    group: AdministrationGroups.promotionsUpsells,
    order: AdministrationGroupOrder.promotionsUpsells,
  ),
  posOrderLinePositionKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Order lines position',
      es: 'Posición de las líneas de pedido',
      he: 'מיקום שורות ההזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Sets where the order list appears on screen.',
      es: 'Define dónde aparece la lista de pedidos en pantalla.',
      he: 'קובע היכן יוצגו שורות ההזמנה במסך.',
    ),
    description: AdminLocalizedText(
      en: 'Pick LEFT for portrait layouts, RIGHT for wide displays next to the catalog.',
      es: 'Elige IZQUIERDA para diseños verticales y DERECHA para pantallas anchas junto al catálogo.',
      he: 'בחר שמאל למסכים צרים וימין למסכים רחבים לצד הקטלוג.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  orderLineForEachProductKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Separate line for each product',
      es: 'Línea separada para cada producto',
      he: 'שורת הזמנה נפרדת לכל מוצר',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls whether repeated scans of the same product create new lines or increase the quantity on a single line.',
      es: 'Controla si los escaneos repetidos del mismo producto crean nuevas líneas o aumentan la cantidad en una sola línea.',
      he: 'קובע אם סריקות חוזרות של אותו מוצר יוצרות שורה חדשה או מגדילות את הכמות באותה שורה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable this if you want each scan or selection of the same product to appear as a separate order line (useful for kitchen tickets or individual item tracking). Keep it disabled to aggregate quantities of the same product into one line.',
      es: 'Activa esta opción si quieres que cada escaneo o selección del mismo producto aparezca como una línea de pedido separada (útil para tickets de cocina o seguimiento individual de artículos). Déjala desactivada para agrupar la cantidad del mismo producto en una sola línea.',
      he: 'הפעילו אם אתם רוצים שכל סריקה או בחירה של אותו מוצר תופיע כשורת הזמנה נפרדת (שימושי לכרטיסי מטבח או מעקב יחידני). השאירו כבוי כדי לצבור כמות של אותו מוצר בשורה אחת.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  posShowSummaryFormKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show summary form',
      es: 'Mostrar formulario de resumen',
      he: 'הצגת טופס סיכום',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays a summary screen before finalizing the order.',
      es: 'Muestra una pantalla de resumen antes de finalizar el pedido.',
      he: 'מציג מסך סיכום לפני השלמת ההזמנה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable to show order summary and allow review before checkout.',
      es: 'Activa para mostrar el resumen del pedido y permitir revisión antes del cobro.',
      he: 'הפעילו להצגת סיכום הזמנה ולאפשר בדיקה לפני תשלום.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  buttonFastPaymentOnAccountKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Fast payment: on account',
      es: 'Pago rápido: a cuenta',
      he: 'תשלום מהיר: חיוב חשבון',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a quick button for on-account charges.',
      es: 'Agrega un botón rápido para cargos a cuenta.',
      he: 'מוסיף כפתור מהיר לחיוב על חשבון.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for B2B or members who commonly charge purchases to an account.',
      es: 'Activa para B2B o socios que suelen cargar compras a cuenta.',
      he: 'הפעילו עבור לקוחות עסקיים או חברי מועדון שמחייבים חשבון.',
    ),
    group: AdministrationGroups.fastTender,
    order: AdministrationGroupOrder.fastTender,
  ),
  maxDiscountPercentageKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Maximum discount percentage',
      es: 'Porcentaje máximo de descuento',
      he: 'אחוז הנחה מרבי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Caps the discount percentage the POS will allow.',
      es: 'Limita el porcentaje de descuento permitido por el POS.',
      he: 'מגדיר את שיעור ההנחה המקסימלי שמותר במסוף.',
    ),
    description: AdminLocalizedText(
      en: 'Protect margins by preventing staff from discounting above this limit.',
      es: 'Protege el margen evitando descuentos por encima de este límite.',
      he: 'שומר על רווחיות באמצעות הגבלת שיעור ההנחה לעובדים.',
    ),
    group: AdministrationGroups.tipsTaxes,
    order: AdministrationGroupOrder.tipsTaxes,
  ),
  defaultManualDiscountMethodKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Default manual discount method',
      es: 'Método de descuento manual predeterminado',
      he: 'שיטת הנחה ידנית ברירת מחדל',
    ),
    tooltip: AdminLocalizedText(
      en: 'Sets the default discount calculation method when applying manual discounts.',
      es: 'Establece el método de cálculo de descuento predeterminado al aplicar descuentos manuales.',
      he: 'מגדיר את שיטת חישוב ההנחה ברירת המחדל בעת החלת הנחות ידניות.',
    ),
    description: AdminLocalizedText(
      en: 'Choose whether discounts are calculated as percentage or fixed amount by default.',
      es: 'Elige si los descuentos se calculan como porcentaje o monto fijo por defecto.',
      he: 'בחרו האם הנחות מחושבות כאחוז או כסכום קבוע כברירת מחדל.',
    ),
    group: AdministrationGroups.paymentTipsDiscounts,
    order: AdministrationGroupOrder.paymentTipsDiscounts,
  ),
  creditNoteApplicabilityKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Credit note applicability',
      es: 'Aplicabilidad de nota de crédito',
      he: 'יישום שובר זיכוי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls how credit notes can be applied to payments: 0 = Complete payment only (one time), 1 = Unique payment or partial (complete or partial), 2 = Multiple payments allowed.',
      es: 'Controla cómo se pueden aplicar las notas de crédito a los pagos: 0 = Solo pago completo (una vez), 1 = Pago único o parcial (completo o parcial), 2 = Múltiples pagos permitidos.',
      he: 'שולט כיצד ניתן להחיל שוברי זיכוי על תשלומים: 0 = תשלום מלא בלבד (פעם אחת), 1 = תשלום ייחודי או חלקי (מלא או חלקי), 2 = מרובים תשלומים מותרים.',
    ),
    description: AdminLocalizedText(
      en: 'Set the credit note applicability rule: 0 = Allow only complete payment - One Time (no partial), 1 = Allow unique payment or Partial (Complete or Partial), 2 = Allow credit note to multiple payments.',
      es: 'Establece la regla de aplicabilidad de nota de crédito: 0 = Permitir solo pago completo - Una vez (sin parcial), 1 = Permitir pago único o parcial (completo o parcial), 2 = Permitir nota de crédito a múltiples pagos.',
      he: 'הגדר את כלל היישום של שובר זיכוי: 0 = אפשר רק תשלום מלא - פעם אחת (ללא חלקי), 1 = אפשר תשלום ייחודי או חלקי (מלא או חלקי), 2 = אפשר שובר זיכוי למספר תשלומים.',
    ),
    group: AdministrationGroups.paymentTipsDiscounts,
    order: AdministrationGroupOrder.paymentTipsDiscounts,
  ),
  enablePriceChangeKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable price change',
      es: 'Habilitar cambio de precio',
      he: 'הפעלת שינוי מחיר',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows staff to manually override product prices during order entry.',
      es: 'Permite al personal modificar manualmente los precios de productos durante la entrada del pedido.',
      he: 'מאפשר לעובדים לשנות ידנית את מחירי המוצרים בעת הזנת הזמנה.',
    ),
    description: AdminLocalizedText(
      en: 'Useful for special pricing, negotiations, or price adjustments. Enable only for authorized staff.',
      es: 'Útil para precios especiales, negociaciones o ajustes de precio. Activar solo para personal autorizado.',
      he: 'שימושי למחירים מיוחדים, משא ומתן או התאמות מחיר. הפעילו רק לעובדים מורשים.',
    ),
    group: AdministrationGroups.checkoutWorkflow,
    order: AdministrationGroupOrder.checkoutWorkflow,
  ),
  enableOrderDiscountKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable order discount',
      es: 'Habilitar descuento en pedido',
      he: 'הפעלת הנחה על הזמנה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows applying discounts to the entire order, not just individual items.',
      es: 'Permite aplicar descuentos a todo el pedido, no solo a artículos individuales.',
      he: 'מאפשר להחיל הנחות על כל ההזמנה, לא רק על פריטים בודדים.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for promotions, loyalty rewards, or manager-approved discounts on complete orders.',
      es: 'Activar para promociones, recompensas de fidelización o descuentos aprobados por el gerente en pedidos completos.',
      he: 'הפעילו למבצעים, תגמולי נאמנות או הנחות שאושרו על ידי מנהל על הזמנות שלמות.',
    ),
    group: AdministrationGroups.paymentTipsDiscounts,
    order: AdministrationGroupOrder.paymentTipsDiscounts,
  ),
  posReceiptPrintingKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable receipt printing',
      es: 'Habilitar impresión de recibo',
      he: 'הפעלת הדפסת קבלה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls whether receipts are automatically printed after payment.',
      es: 'Controla si los recibos se imprimen automáticamente después del pago.',
      he: 'קובע האם קבלות מודפסות אוטומטית לאחר התשלום.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, receipts will be printed automatically upon order completion. Disable for paperless or manual printing workflows.',
      es: 'Cuando está activado, los recibos se imprimirán automáticamente al completar el pedido. Desactivar para flujos sin papel o impresión manual.',
      he: 'כאשר מופעל, קבלות יודפסו אוטומטית עם השלמת ההזמנה. השביתו לזרימת עבודה ללא נייר או הדפסה ידנית.',
    ),
    group: AdministrationGroups.printingMessaging,
    order: AdministrationGroupOrder.printingMessaging,
  ),
  printReceiptTwiceKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Print receipt twice',
      es: 'Imprimir recibo dos veces',
      he: 'הדפסת קבלה פעמיים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Prints each receipt twice automatically.',
      es: 'Imprime cada recibo dos veces automáticamente.',
      he: 'מדפיס כל קבלה פעמיים אוטומטית.',
    ),
    description: AdminLocalizedText(
      en: 'Useful for businesses that need a customer copy and a merchant copy of each receipt.',
      es: 'Útil para negocios que necesitan una copia para el cliente y otra para el comerciante de cada recibo.',
      he: 'שימושי לעסקים הזקוקים לעותק ללקוח ועותק למוכר מכל קבלה.',
    ),
    group: AdministrationGroups.printingMessaging,
    order: AdministrationGroupOrder.printingMessaging,
  ),
  useResolutionKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Use resolution',
      es: 'Usar resolución',
      he: 'שימוש ברזולוציה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Enables resolution-based display settings for optimal screen rendering.',
      es: 'Habilita la configuración de visualización basada en resolución para una representación óptima de la pantalla.',
      he: 'מאפשר הגדרות תצוגה מבוססות רזולוציה לרינדור מסך אופטימלי.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, the system will use resolution settings to optimize display quality and layout for different screen sizes and resolutions.',
      es: 'Cuando está activado, el sistema utilizará la configuración de resolución para optimizar la calidad y el diseño de la visualización para diferentes tamaños y resoluciones de pantalla.',
      he: 'כאשר מופעל, המערכת תשתמש בהגדרות רזולוציה כדי לייעל את איכות התצוגה והפריסה עבור גדלי מסך ורזולוציות שונים.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  buttonPrintToKitchenKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show print-to-kitchen button',
      es: 'Mostrar botón de impresión a cocina',
      he: 'הצגת כפתור הדפסה למטבח',
    ),
    tooltip: AdminLocalizedText(
      en: 'Adds a "Print to Kitchen" button on the order screen to send kitchen slips without completing payment.',
      es: 'Añade un botón "Imprimir a Cocina" en la pantalla de pedido para enviar comandas sin finalizar el pago.',
      he: 'מוסיף כפתור "הדפסה למטבח" במסך ההזמנה לשליחת פתקי מטבח ללא השלמת תשלום.',
    ),
    description: AdminLocalizedText(
      en: 'Disable this button if local regulations prohibit issuing kitchen slips or pre-fiscal documents before payment (e.g. Colombia DIAN regulations). Leave enabled for standard table-service and fast-food workflows.',
      es: 'Desactive este botón si las regulaciones locales prohíben emitir comandas o documentos pre-fiscales antes del pago (p. ej. normativa DIAN de Colombia). Déjelo activo para flujos estándar de servicio de mesa o comida rápida.',
      he: 'השביתו אם הרגולציה המקומית אוסרת הפקת פתקי מטבח לפני תשלום (למשל תקנות DIAN בקולומביה). השאירו מופעל לשירות שולחני ומסעדות מהירות.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),
  buttonPrintPreReceiptKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show pre-receipt button',
      es: 'Mostrar botón de pre-recibo',
      he: 'הצגת כפתור חשבונית ביניים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows printing a draft receipt before final payment.',
      es: 'Permite imprimir un recibo preliminar antes de pagar.',
      he: 'מאפשר להדפיס חשבונית ביניים לפני תשלום.',
    ),
    description: AdminLocalizedText(
      en: 'Handy when guests need to review charges before paying. Disable in jurisdictions where pre-receipts are legally restricted.',
      es: 'Útil cuando el cliente necesita revisar los cargos antes de pagar. Desactivar en jurisdicciones donde los pre-recibos estén legalmente restringidos.',
      he: 'מתאים כאשר הלקוח מעוניין לעבור על החיובים לפני התשלום. השביתו במדינות שבהן חשבוניות ביניים אסורות בחוק.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),

  scaleWeightDeltaErrorRangeAboveKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Weight tolerance above (grams)',
      es: 'Tolerancia de peso superior (gramos)',
      he: 'טולרנס משקל מעל (גרם)',
    ),
    tooltip: AdminLocalizedText(
      en: 'Maximum allowed positive variance from expected weight.',
      es: 'Variación positiva máxima permitida respecto al peso esperado.',
      he: 'הסטייה החיובית המקסימלית המותרת ביחס למשקל הצפוי.',
    ),
    description: AdminLocalizedText(
      en: 'Keeps scales from accepting overweight items that could trigger shrink.',
      es: 'Evita que la balanza acepte pesos superiores que generen merma.',
      he: 'מגן מפני קבלת משקל עודף שעשוי לגרום להפסד.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  scaleWeightDeltaErrorRangeBelowKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Weight tolerance below (grams)',
      es: 'Tolerancia de peso inferior (gramos)',
      he: 'טולרנס משקל מתחת (גרם)',
    ),
    tooltip: AdminLocalizedText(
      en: 'Maximum allowed negative variance from expected weight.',
      es: 'Variación negativa máxima permitida respecto al peso esperado.',
      he: 'הסטייה השלילית המקסימלית המותרת ביחס למשקל הצפוי.',
    ),
    description: AdminLocalizedText(
      en: 'Prevents under-weighing items which could undercharge customers.',
      es: 'Evita pesar por debajo y cobrar de menos a los clientes.',
      he: 'מונע שקלול חסר שעלול לגרום לחיוב חסר.',
    ),
    group: AdministrationGroups.scanningWeighing,
    order: AdministrationGroupOrder.scanningWeighing,
  ),
  openCashTrayKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Open cash drawer on sale',
      es: 'Abrir cajón de efectivo en la venta',
      he: 'פתיחת קופת מזומנים במכירה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Triggers the drawer to pop when a transaction closes.',
      es: 'Hace que el cajón se abra al cerrar una transacción.',
      he: 'פותח את הקופה כשעסקה נסגרת.',
    ),
    description: AdminLocalizedText(
      en: 'Disable for card-only stations or where the drawer should stay locked.',
      es: 'Desactiva en puestos solo tarjeta o cuando el cajón debe permanecer cerrado.',
      he: 'כבה בעמדות ללא מזומן או כאשר חייבים להשאיר את הקופה נעולה.',
    ),
    group: AdministrationGroups.openingControls,
    order: AdministrationGroupOrder.openingControls,
  ),
  allowDayNoCloseStartingKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Allow day start without closing prior day',
      es: 'Permitir iniciar día sin cerrar el anterior',
      he: 'לאפשר פתיחת יום חדש ללא סגירת הקודם',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls whether a cashier can start a new day without closing the prior one.',
      es: 'Controla si un cajero puede iniciar un día sin cerrar el anterior.',
      he: 'קובע אם ניתן לפתוח יום קופה חדש בלי לסגור את הקודם.',
    ),
    description: AdminLocalizedText(
      en: 'Keep disabled to enforce proper end-of-day reconciliation.',
      es: 'Mantén desactivado para obligar el cierre y conciliación diaria.',
      he: 'השאירו כבוי כדי לחייב סגירה ויישור יום בקופה.',
    ),
    group: AdministrationGroups.closingCompliance,
    order: AdministrationGroupOrder.closingCompliance,
  ),
  startingDayAmountFromPreviousDayKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Carry over previous day float',
      es: 'Trasladar fondo del día anterior',
      he: 'העברת יתרת קופה מהיום הקודם',
    ),
    tooltip: AdminLocalizedText(
      en: 'Uses the last closing amount as the next starting float.',
      es: 'Usa el monto del cierre como fondo inicial del siguiente día.',
      he: 'משתמש בסכום הסגירה כיתרת פתיחה ליום הבא.',
    ),
    description: AdminLocalizedText(
      en: 'Enable if you roll balances instead of resetting floats daily.',
      es: 'Activa si arrastras balances en vez de reiniciar el fondo cada día.',
      he: 'הפעילו אם אתם ממשיכים עם יתרת הסגירה במקום לאפס כל בוקר.',
    ),
    group: AdministrationGroups.dayRollover,
    order: AdministrationGroupOrder.dayRollover,
  ),
  moneyCountingEndDayKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Require money counting at day end',
      es: 'Requerir conteo de dinero al cierre',
      he: 'חובת ספירת כסף בסוף יום',
    ),
    tooltip: AdminLocalizedText(
      en: 'Forces a physical cash count during closing.',
      es: 'Obliga a realizar un conteo físico de efectivo al cerrar.',
      he: 'מחייב לספור מזומן פיזית בסוף יום.',
    ),
    description: AdminLocalizedText(
      en: 'Keep on for strong accountability and loss prevention.',
      es: 'Déjalo activo para controles más estrictos y evitar pérdidas.',
      he: 'שמרו פעיל כדי למנוע הפסדים ולחזק את הבקרה.',
    ),
    group: AdministrationGroups.closingCompliance,
    order: AdministrationGroupOrder.closingCompliance,
  ),
  paymentsCountingEndDayKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Require payment reconciliation',
      es: 'Requerir conciliación de pagos',
      he: 'חובת התאמת אמצעי תשלום',
    ),
    tooltip: AdminLocalizedText(
      en: 'Prompts the cashier to confirm totals per method at close.',
      es: 'Solicita al cajero confirmar totales por método al cerrar.',
      he: 'מבקש מהקופאי לאשר סכומים לכל אמצעי תשלום בסגירה.',
    ),
    description: AdminLocalizedText(
      en: 'Enforce to catch discrepancies before the drawer is closed.',
      es: 'Úsalo para detectar discrepancias antes de cerrar el cajón.',
      he: 'מונע פערים לפני סגירת הקופה.',
    ),
    group: AdministrationGroups.closingCompliance,
    order: AdministrationGroupOrder.closingCompliance,
  ),
  setStartingDayAmountKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Allow editing starting amount',
      es: 'Permitir editar fondo inicial',
      he: 'לאפשר עריכת סכום פתיחה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Lets managers adjust the float when opening the drawer.',
      es: 'Permite a los gerentes ajustar el fondo al abrir la caja.',
      he: 'מאפשר למנהלים לשנות את סכום הפתיחה בקופה.',
    ),
    description: AdminLocalizedText(
      en: 'Disable to keep a fixed float every morning.',
      es: 'Desactiva para mantener un fondo fijo cada mañana.',
      he: 'כבה אם רוצים סכום פתיחה קבוע מדי יום.',
    ),
    group: AdministrationGroups.openingControls,
    order: AdministrationGroupOrder.openingControls,
  ),
  enableBlindCashtrayKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Enable blind cash counts',
      es: 'Habilitar conteos ciegos de caja',
      he: 'הפעלת ספירת קופה עיוורת',
    ),
    tooltip: AdminLocalizedText(
      en: 'Hides expected totals so cashiers count without hints.',
      es: 'Oculta los totales esperados para que el cajero cuente sin pistas.',
      he: 'מסתיר את הסכומים הצפויים כדי שהקופאי יספור בלי רמזים.',
    ),
    description: AdminLocalizedText(
      en: 'Improves accuracy by preventing anchoring to system totals.',
      es: 'Mejora la precisión evitando que se anclen a cifras del sistema.',
      he: 'משפר דיוק כי אין התבססות על סכומים במערכת.',
    ),
    group: AdministrationGroups.countingAccuracy,
    order: AdministrationGroupOrder.countingAccuracy,
  ),
  startingDayAmountKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Starting day cash amount',
      es: 'Fondo inicial de caja',
      he: 'סכום פתיחת יום בקופה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Default float loaded into the drawer at open.',
      es: 'Fondo predeterminado cargado en el cajón al abrir.',
      he: 'יתרת מזומן התחלתית בעת פתיחת קופה.',
    ),
    description: AdminLocalizedText(
      en: 'Adjust to match the denomination pack your staff counts each morning.',
      es: 'Ajusta según el paquete de denominaciones que cuenta el personal cada mañana.',
      he: 'התאם לסכום שהצוות מכין בתחילת כל יום.',
    ),
    group: AdministrationGroups.floatAmount,
    order: AdministrationGroupOrder.floatAmount,
  ),
  openFunctionPositionFormKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Open function position form',
      es: 'Abrir formulario de función de posición',
      he: 'פתיחת טופס פונקציית עמדה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Shows the position function form when working with table or position screens.',
      es: 'Muestra el formulario de función de posición al trabajar con pantallas de mesas o posiciones.',
      he: 'מציג את טופס פונקציית העמדה בעת עבודה עם מסכי שולחנות או עמדות.',
    ),
    description: AdminLocalizedText(
      en: 'Enable this if your workflow relies on the position function form for assigning or managing tables, seats or kitchen positions. Disable it to simplify the restaurant view and hide this advanced option from staff.',
      es: 'Activa esta opción si tu flujo de trabajo depende del formulario de función de posición para asignar o gestionar mesas, asientos o posiciones de cocina. Desactívala para simplificar la vista de restaurante y ocultar esta opción avanzada al personal.',
      he: 'הפעילו אם זרימת העבודה שלכם משתמשת בטופס פונקציית העמדה כדי לשייך או לנהל שולחנות, מקומות ישיבה או עמדות מטבח. כבו כדי לפשט את מסך המסעדה ולהסתיר אפשרות מתקדמת זו מהצוות.',
    ),
  ),
  showNewOrderButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show new order button',
      es: 'Mostrar botón nuevo pedido',
      he: 'הצגת כפתור הזמנה חדשה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Displays the quick action to start a fresh order from the entry screen.',
      es: 'Muestra la acción rápida para iniciar un nuevo pedido desde la entrada.',
      he: 'מציג פעולה מהירה לפתיחת הזמנה חדשה ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Disable only in kiosk scenarios where orders open elsewhere.',
      es: 'Desactívalo solo en kioscos donde los pedidos se abren en otra pantalla.',
      he: 'כבה רק בקיוסקים שבהם ההזמנה נפתחת במקום אחר.',
    ),
    group: AdministrationGroups.primaryEntry,
    order: AdministrationGroupOrder.primaryEntry,
  ),
  showOrdersButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show orders button',
      es: 'Mostrar botón de pedidos',
      he: 'הצגת כפתור הזמנות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Opens the orders list from the entry screen.',
      es: 'Abre la lista de pedidos desde la pantalla inicial.',
      he: 'פותח את רשימת ההזמנות ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Critical for managers and hosts to manage in-flight orders.',
      es: 'Crucial para gerentes y anfitriones que gestionan pedidos en curso.',
      he: 'חיוני למנהלים ולאנשי שליטה על הזמנות פעילות.',
    ),
    group: AdministrationGroups.primaryEntry,
    order: AdministrationGroupOrder.primaryEntry,
  ),
  showCurrentOrdersButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show current orders button',
      es: 'Mostrar botón pedidos actuales',
      he: 'הצגת כפתור הזמנות נוכחיות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Takes the user directly to the live docket view.',
      es: 'Lleva al usuario directo a la vista de pedidos en curso.',
      he: 'מעביר ישירות למסך ניהול ההזמנות הפעילות.',
    ),
    description: AdminLocalizedText(
      en: 'Enable in dine-in or bars that juggle multiple open tabs.',
      es: 'Activa en salón o bares que manejan múltiples cuentas abiertas.',
      he: 'הפעילו במסעדות או ברים עם מספר שולחנות פתוחים.',
    ),
    group: AdministrationGroups.primaryEntry,
    order: AdministrationGroupOrder.primaryEntry,
  ),
  showManagementButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show management button',
      es: 'Mostrar botón de gestión',
      he: 'הצגת כפתור ניהול',
    ),
    tooltip: AdminLocalizedText(
      en: 'Provides quick access to the management module.',
      es: 'Ofrece acceso rápido al módulo de gestión.',
      he: 'מספק גישה מהירה למסך הניהול.',
    ),
    description: AdminLocalizedText(
      en: 'Keep enabled for manager roles; hide to simplify the entry screen for staff.',
      es: 'Mantenlo para roles gerenciales; ocúltalo si quieres simplificar la pantalla para el personal.',
      he: 'השאירו למנהלים, אך ניתן להסתיר כדי לפשט מסך לעובדים.',
    ),
    group: AdministrationGroups.managementBackOffice,
    order: AdministrationGroupOrder.managementBackOffice,
  ),
  showCustomersButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show customers button',
      es: 'Mostrar botón clientes',
      he: 'הצגת כפתור לקוחות',
    ),
    tooltip: AdminLocalizedText(
      en: 'Opens the customer management view from entry.',
      es: 'Abre la gestión de clientes desde la entrada.',
      he: 'פותח את מסך ניהול הלקוחות ממסך הכניסה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable when staff frequently search and register customers.',
      es: 'Actívalo si el personal busca o registra clientes a menudo.',
      he: 'הפעילו אם הצוות מחפש או רושם לקוחות לעיתים קרובות.',
    ),
    group: AdministrationGroups.managementBackOffice,
    order: AdministrationGroupOrder.managementBackOffice,
  ),
  showInventoryChangesButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show inventory changes button',
      es: 'Mostrar botón cambios de inventario',
      he: 'הצגת כפתור שינויי מלאי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Links to the stock adjustments module.',
      es: 'Enlaza con el módulo de ajustes de stock.',
      he: 'מקשר למסך התאמות מלאי.',
    ),
    description: AdminLocalizedText(
      en: 'Give access to managers or stock clerks; hide for front-of-house roles.',
      es: 'Otorga acceso a gerentes o encargados de stock; oculta al personal de sala.',
      he: 'תנו גישה לאחראי מלאי; הסתירו מעובדי שירות.',
    ),
    group: AdministrationGroups.managementBackOffice,
    order: AdministrationGroupOrder.managementBackOffice,
  ),
  showCashTrayButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show cash tray button',
      es: 'Mostrar botón de caja',
      he: 'הצגת כפתור קופת מזומן',
    ),
    tooltip: AdminLocalizedText(
      en: 'Opens the cash drawer management module.',
      es: 'Abre el módulo de gestión de la caja.',
      he: 'פותח את מודול ניהול הקופה.',
    ),
    description: AdminLocalizedText(
      en: 'Enable for supervisors who balance tills; hide for attendants without permissions.',
      es: 'Actívalo para supervisores que cuadran cajas; ocúltalo para personal sin permisos.',
      he: 'הפעילו למנהלים המטפלים בקופה; הסתירו מעובדים ללא הרשאה.',
    ),
    group: AdministrationGroups.managementBackOffice,
    order: AdministrationGroupOrder.managementBackOffice,
  ),
  noRetailCustomerSaleKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'No retail customer sale',
      es: 'Sin venta a cliente minorista',
      he: 'ללא מכירה ללקוח קמעונאי',
    ),
    tooltip: AdminLocalizedText(
      en: 'Prevents sales to retail customers in the POS system.',
      es: 'Previene ventas a clientes minoristas en el sistema POS.',
      he: 'מונע מכירות ללקוחות קמעונאיים במערכת ה-POS.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, the system will not allow sales to retail customers. Useful for B2B-only operations.',
      es: 'Cuando está activado, el sistema no permitirá ventas a clientes minoristas. Útil para operaciones solo B2B.',
      he: 'כאשר מופעל, המערכת לא תאפשר מכירות ללקוחות קמעונאיים. שימושי לפעולות B2B בלבד.',
    ),
    group: AdministrationGroups.customerDefaults,
    order: AdministrationGroupOrder.customerDefaults,
  ),
  showSecondScreenButtonKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Show second screen button',
      es: 'Mostrar botón de segunda pantalla',
      he: 'הצגת כפתור מסך שני',
    ),
    tooltip: AdminLocalizedText(
      en: 'Shows a button on the order screen to send the order to the customer-facing second screen.',
      es: 'Muestra un botón en la pantalla de pedido para enviar el pedido a la segunda pantalla orientada al cliente.',
      he: 'מציג כפתור במסך ההזמנה לשליחת ההזמנה למסך השני שמופנה ללקוח.',
    ),
    description: AdminLocalizedText(
      en: 'Enable this if your station uses a customer display (second screen) and staff need a quick way to broadcast the current order.',
      es: 'Actívalo si tu estación utiliza una pantalla para el cliente (segunda pantalla) y el personal necesita una forma rápida de mostrar el pedido actual.',
      he: 'הפעילו אם בעמדה יש תצוגת לקוח (מסך שני) והצוות צריך דרך מהירה לשדר את ההזמנה הנוכחית.',
    ),
    group: AdministrationGroups.quickActions,
    order: AdministrationGroupOrder.quickActions,
  ),
  buttonBorderRadiusKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Buttons border radius',
      es: 'Radio de borde de botones',
      he: 'רדיוס פינות של כפתורים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls how rounded buttons are across the app.',
      es: 'Controla qué tan redondeados son los botones en toda la app.',
      he: 'שולט עד כמה הכפתורים מעוגלים בכל האפליקציה.',
    ),
    description: AdminLocalizedText(
      en: 'Set the button corner radius in pixels. Higher values make buttons more rounded. Applies immediately.',
      es: 'Establece el radio de esquina de los botones en píxeles. Valores más altos hacen los botones más redondeados. Se aplica inmediatamente.',
      he: 'קבעו את רדיוס פינות הכפתורים בפיקסלים. ערכים גבוהים יוצרים כפתורים מעוגלים יותר. חל מיידית.',
    ),
    group: AdministrationGroups.workflow,
    order: AdministrationGroupOrder.workflow,
  ),
  surfaceBorderRadiusKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Surface border radius',
      es: 'Radio de borde de superficies',
      he: 'רדיוס פינות של משטחים',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls rounding for cards, dialogs, inputs, lists and most UI surfaces.',
      es: 'Controla el redondeo de tarjetas, diálogos, entradas, listas y la mayoría de superficies.',
      he: 'שולט בעיגול של כרטיסים, דיאלוגים, שדות קלט, רשימות ורוב המשטחים בממשק.',
    ),
    description: AdminLocalizedText(
      en: 'Set the general corner radius in pixels for the app UI. Applies immediately.',
      es: 'Establece el radio de esquina general en píxeles para la interfaz. Se aplica inmediatamente.',
      he: 'קבעו את רדיוס הפינות הכללי בפיקסלים לממשק האפליקציה. חל מיידית.',
    ),
    group: AdministrationGroups.workflow,
    order: AdministrationGroupOrder.workflow,
  ),
  matrixXAtributeKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Matrix X attribute',
      es: 'Atributo X de matriz',
      he: 'תכונת X של מטריצה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Controls the X-axis attribute display for matrix products.',
      es: 'Controla la visualización del atributo del eje X para productos de matriz.',
      he: 'שולט בתצוגת תכונת ציר X למוצרי מטריצה.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, displays the X-axis attribute (e.g., size, color) in matrix product configurations. Useful for products with multiple variant combinations.',
      es: 'Cuando está activado, muestra el atributo del eje X (por ejemplo, talla, color) en las configuraciones de productos de matriz. Útil para productos con múltiples combinaciones de variantes.',
      he: 'כאשר מופעל, מציג את תכונת ציר X (למשל, מידה, צבע) בהגדרות מוצרי מטריצה. שימושי למוצרים עם קומבינציות וריאנטים מרובות.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  useMatrixKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Use matrix',
      es: 'Usar matriz',
      he: 'שימוש במטריצה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Enables matrix functionality for products with variant combinations.',
      es: 'Habilita la funcionalidad de matriz para productos con combinaciones de variantes.',
      he: 'מאפשר פונקציונליות מטריצה למוצרים עם קומבינציות וריאנטים.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, allows products to use matrix configurations for size/color/attribute combinations. Essential for fashion, electronics, or any products with multiple variants.',
      es: 'Cuando está activado, permite que los productos usen configuraciones de matriz para combinaciones de talla/color/atributo. Esencial para moda, electrónica o cualquier producto con múltiples variantes.',
      he: 'כאשר מופעל, מאפשר למוצרים להשתמש בהגדרות מטריצה לקומבינציות של מידה/צבע/תכונה. חיוני לאופנה, אלקטרוניקה או כל מוצר עם וריאנטים מרובים.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  multipleMatrixSaleSelectionKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Multiple matrix selection',
      es: 'Selección múltiple de matriz',
      he: 'בחירת מטריצה מרובה',
    ),
    tooltip: AdminLocalizedText(
      en: 'Allows selecting multiple matrix variants in one flow.',
      es: 'Permite seleccionar múltiples variantes de matriz en un solo flujo.',
      he: 'מאפשר לבחור מספר וריאנטים של מטריצה בזרימה אחת.',
    ),
    description: AdminLocalizedText(
      en: 'When enabled, users can choose and add multiple matrix combinations (size/color/attribute) to the order at once instead of one by one.',
      es: 'Cuando está activado, los usuarios pueden elegir y agregar múltiples combinaciones de matriz (talla/color/atributo) al pedido de una sola vez en lugar de una por una.',
      he: 'כאשר מופעל, ניתן לבחור ולהוסיף מספר שילובי מטריצה (מידה/צבע/תכונה) להזמנה בבת אחת במקום אחד‑אחד.',
    ),
    group: AdministrationGroups.catalogPresentation,
    order: AdministrationGroupOrder.catalogPresentation,
  ),
  // Inventory counting
  receptionWithCostKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Reception with cost', es: 'Recepción con costo', he: 'קבלה עם עלות'),
    tooltip: AdminLocalizedText(en: 'Include cost in reception workflow.', es: 'Incluir costo en el flujo de recepción.', he: 'כולל עלות בזרימת קבלה.'),
    description: AdminLocalizedText(en: 'When enabled, receptions can record and display cost.', es: 'Cuando está activado, las recepciones pueden registrar y mostrar costo.', he: 'כאשר מופעל, קבלות יכולות לכלול ולתצוגת עלות.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  inventoryCountingEnableReasonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Enable reason', es: 'Habilitar motivo', he: 'הפעלת סיבה'),
    tooltip: AdminLocalizedText(en: 'Require reason for inventory counting.', es: 'Requerir motivo para conteo de inventario.', he: 'חובה להזין סיבה לספירת מלאי.'),
    description: AdminLocalizedText(en: 'When enabled, users must enter a reason when performing inventory counting.', es: 'Cuando está activado, el usuario debe ingresar un motivo al realizar conteo.', he: 'כאשר מופעל, יש להזין סיבה בעת ספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  inventoryCountingEnableSerialNumberKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Enable serial number', es: 'Habilitar número de serie', he: 'הפעלת מספר סידורי'),
    tooltip: AdminLocalizedText(en: 'Track serial numbers in inventory counting.', es: 'Rastrear números de serie en conteo.', he: 'מעקב אחר מספרים סידוריים בספירת מלאי.'),
    description: AdminLocalizedText(en: 'When enabled, serial numbers can be captured during inventory counting.', es: 'Cuando está activado, se pueden capturar números de serie durante el conteo.', he: 'כאשר מופעל, ניתן להזין מספרים סידוריים בספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  inventoryCountingEnableLotNumberKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Enable lot number', es: 'Habilitar número de lote', he: 'הפעלת מספר אצווה'),
    tooltip: AdminLocalizedText(en: 'Track lot numbers in inventory counting.', es: 'Rastrear números de lote en conteo.', he: 'מעקב אחר מספרי אצווה בספירת מלאי.'),
    description: AdminLocalizedText(en: 'When enabled, lot numbers can be captured during inventory counting.', es: 'Cuando está activado, se pueden capturar números de lote durante el conteo.', he: 'כאשר מופעל, ניתן להזין מספרי אצווה בספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  quantityChangePermissionKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Quantity change permission', es: 'Permiso de cambio de cantidad', he: 'הרשאת שינוי כמות'),
    tooltip: AdminLocalizedText(en: 'Allow changing quantity in counting.', es: 'Permitir cambiar cantidad en conteo.', he: 'מאפשר שינוי כמות בספירה.'),
    description: AdminLocalizedText(en: 'Controls whether users can edit quantities during inventory counting.', es: 'Controla si los usuarios pueden editar cantidades durante el conteo.', he: 'קובע אם ניתן לערוך כמויות במהלך ספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showAddReceptionButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show add reception button', es: 'Mostrar botón agregar recepción', he: 'הצגת כפתור הוספת קבלה'),
    tooltip: AdminLocalizedText(en: 'Show button to add new reception.', es: 'Mostrar botón para agregar nueva recepción.', he: 'מציג כפתור להוספת קבלה חדשה.'),
    description: AdminLocalizedText(en: 'When enabled, the add reception button is visible in the UI.', es: 'Cuando está activado, el botón de agregar recepción es visible.', he: 'כאשר מופעל, כפתור הוספת קבלה מוצג בממשק.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showAddInventoryCountingButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show add counting button', es: 'Mostrar botón agregar conteo', he: 'הצגת כפתור הוספת ספירה'),
    tooltip: AdminLocalizedText(en: 'Show button to add new inventory counting.', es: 'Mostrar botón para agregar nuevo conteo.', he: 'מציג כפתור להוספת ספירת מלאי חדשה.'),
    description: AdminLocalizedText(en: 'When enabled, the add inventory counting button is visible.', es: 'Cuando está activado, el botón de agregar conteo es visible.', he: 'כאשר מופעל, כפתור הוספת ספירה מוצג.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  filterInventoryCountingByEmployeeKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Filter counting by employee', es: 'Filtrar conteo por empleado', he: 'סינון ספירה לפי עובד'),
    tooltip: AdminLocalizedText(en: 'Filter inventory counting list by employee.', es: 'Filtrar lista de conteo por empleado.', he: 'מסנן רשימת ספירות מלאי לפי עובד.'),
    description: AdminLocalizedText(en: 'When enabled, users can filter inventory counting by employee.', es: 'Cuando está activado, se puede filtrar el conteo por empleado.', he: 'כאשר מופעל, ניתן לסנן ספירות מלאי לפי עובד.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showInventoryCountingItemImageKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show item image', es: 'Mostrar imagen del artículo', he: 'הצגת תמונת פריט'),
    tooltip: AdminLocalizedText(en: 'Show product image in counting.', es: 'Mostrar imagen del producto en conteo.', he: 'מציג תמונת מוצר בספירה.'),
    description: AdminLocalizedText(en: 'When enabled, item images are shown in inventory counting screens.', es: 'Cuando está activado, se muestran imágenes en pantallas de conteo.', he: 'כאשר מופעל, תמונות פריטים מוצגות במסכי ספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  enableDefaultBulkKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Enable default bulk', es: 'Habilitar bulk predeterminado', he: 'הפעלת bulk ברירת מחדל'),
    tooltip: AdminLocalizedText(en: 'Use default bulk mode in counting.', es: 'Usar modo bulk predeterminado en conteo.', he: 'שימוש במצב bulk ברירת מחדל בספירה.'),
    description: AdminLocalizedText(en: 'When enabled, bulk entry is the default mode for inventory counting.', es: 'Cuando está activado, la entrada masiva es el modo predeterminado.', he: 'כאשר מופעל, הזנת bulk היא מצב ברירת המחדל לספירה.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  enableMobileScannerKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Enable mobile scanner', es: 'Habilitar escáner móvil', he: 'הפעלת סורק נייד'),
    tooltip: AdminLocalizedText(en: 'Use device camera as barcode scanner.', es: 'Usar cámara del dispositivo como escáner.', he: 'שימוש במצלמת המכשיר כסורק ברקוד.'),
    description: AdminLocalizedText(en: 'When enabled, the mobile device camera can be used for barcode scanning.', es: 'Cuando está activado, la cámara puede usarse para escanear códigos.', he: 'כאשר מופעל, ניתן להשתמש במצלמה לסריקת ברקוד.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showButtonMoveToWarehouseKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show move to warehouse button', es: 'Mostrar botón mover a almacén', he: 'הצגת כפתור העברה למחסן'),
    tooltip: AdminLocalizedText(en: 'Show button to move items to warehouse.', es: 'Mostrar botón para mover artículos al almacén.', he: 'מציג כפתור להעברת פריטים למחסן.'),
    description: AdminLocalizedText(en: 'When enabled, the move to warehouse action is available.', es: 'Cuando está activado, la acción mover a almacén está disponible.', he: 'כאשר מופעל, פעולת העברה למחסן זמינה.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  enableBarcodeEnterKeyKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Barcode enter key', es: 'Tecla enter en código de barras', he: 'מקש Enter בברקוד'),
    tooltip: AdminLocalizedText(en: 'Submit barcode on enter key.', es: 'Enviar código de barras con tecla enter.', he: 'שליחת ברקוד בלחיצת Enter.'),
    description: AdminLocalizedText(en: 'When enabled, pressing enter after scanning submits the barcode.', es: 'Cuando está activado, Enter envía el código escaneado.', he: 'כאשר מופעל, לחיצת Enter אחרי סריקה שולחת את הברקוד.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  enableShowAllButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show all button', es: 'Botón mostrar todo', he: 'כפתור הצג הכל'),
    tooltip: AdminLocalizedText(en: 'Show button to display all items.', es: 'Mostrar botón para ver todos los artículos.', he: 'מציג כפתור להצגת כל הפריטים.'),
    description: AdminLocalizedText(en: 'When enabled, a show all button is available to list all items.', es: 'Cuando está activado, el botón mostrar todo lista todos los artículos.', he: 'כאשר מופעל, כפתור הצג הכל מציג את כל הפריטים.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showCountingEditButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show counting edit button', es: 'Mostrar botón editar conteo', he: 'הצגת כפתור עריכת ספירה'),
    tooltip: AdminLocalizedText(en: 'Show edit button on counting.', es: 'Mostrar botón editar en conteo.', he: 'מציג כפתור עריכה בספירה.'),
    description: AdminLocalizedText(en: 'When enabled, users can edit inventory counting from the list.', es: 'Cuando está activado, se puede editar el conteo desde la lista.', he: 'כאשר מופעל, ניתן לערוך ספירת מלאי מהרשימה.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showReceptionEditButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show reception edit button', es: 'Mostrar botón editar recepción', he: 'הצגת כפתור עריכת קבלה'),
    tooltip: AdminLocalizedText(en: 'Show edit button on reception.', es: 'Mostrar botón editar en recepción.', he: 'מציג כפתור עריכה בקבלה.'),
    description: AdminLocalizedText(en: 'When enabled, users can edit receptions from the list.', es: 'Cuando está activado, se puede editar recepciones desde la lista.', he: 'כאשר מופעל, ניתן לערוך קבלות מהרשימה.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showCountingViewButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show counting view button', es: 'Mostrar botón ver conteo', he: 'הצגת כפתור צפייה בספירה'),
    tooltip: AdminLocalizedText(en: 'Show view button on counting.', es: 'Mostrar botón ver en conteo.', he: 'מציג כפתור צפייה בספירה.'),
    description: AdminLocalizedText(en: 'When enabled, users can view inventory counting details.', es: 'Cuando está activado, se puede ver el detalle del conteo.', he: 'כאשר מופעל, ניתן לצפות בפרטי ספירת מלאי.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showReceptionViewButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show reception view button', es: 'Mostrar botón ver recepción', he: 'הצגת כפתור צפייה בקבלה'),
    tooltip: AdminLocalizedText(en: 'Show view button on reception.', es: 'Mostrar botón ver en recepción.', he: 'מציג כפתור צפייה בקבלה.'),
    description: AdminLocalizedText(en: 'When enabled, users can view reception details.', es: 'Cuando está activado, se puede ver el detalle de la recepción.', he: 'כאשר מופעל, ניתן לצפות בפרטי קבלה.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  updateCostAfterTaxKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Update cost after tax', es: 'Actualizar costo después de impuesto', he: 'עדכון עלות לאחר מס'),
    tooltip: AdminLocalizedText(en: 'Recalculate cost after tax.', es: 'Recalcular costo después de impuesto.', he: 'חישוב מחדש של עלות לאחר מס.'),
    description: AdminLocalizedText(en: 'When enabled, cost is updated after tax is applied.', es: 'Cuando está activado, el costo se actualiza tras aplicar impuesto.', he: 'כאשר מופעל, העלות מתעדכנת לאחר יישום מס.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showPriceWithTaxKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show price with tax', es: 'Mostrar precio con impuesto', he: 'הצגת מחיר עם מס'),
    tooltip: AdminLocalizedText(en: 'Display prices including tax.', es: 'Mostrar precios con impuesto incluido.', he: 'מציג מחירים כולל מס.'),
    description: AdminLocalizedText(en: 'When enabled, prices are shown including tax.', es: 'Cuando está activado, los precios se muestran con impuesto.', he: 'כאשר מופעל, מחירים מוצגים כולל מס.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  showChooseProductButtonKey: AdministrationMeta(
    label: AdminLocalizedText(en: 'Show choose product button', es: 'Mostrar botón elegir producto', he: 'הצגת כפתור בחירת מוצר'),
    tooltip: AdminLocalizedText(en: 'Show button to choose product.', es: 'Mostrar botón para elegir producto.', he: 'מציג כפתור לבחירת מוצר.'),
    description: AdminLocalizedText(en: 'When enabled, the choose product button is visible.', es: 'Cuando está activado, el botón elegir producto es visible.', he: 'כאשר מופעל, כפתור בחירת מוצר מוצג.'),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
  requestInventoryMovementKey: AdministrationMeta(
    label: AdminLocalizedText(
      en: 'Require request before branch transfer (move out)',
      es: 'Exigir solicitud antes del traslado entre sucursales (salida)',
      he: 'חובה בקשה לפני העברת סניף (יציאה)',
    ),
    tooltip: AdminLocalizedText(
      en: 'When true, non–inventory managers must tap Request on an Opened movement before Transfer from branch; inventory managers can Accept.',
      es: 'Si está activo, quien no es gestor de inventario debe pulsar Solicitar en un movimiento Abierto antes de Transferir desde sucursal; el gestor puede Aceptar.',
      he: 'כאשר מופעל, משתמש שאינו מנהל מלאי חייב ללחוץ "בקשת העברה" על תנועה בפתיחה לפני "העברה מסניף"; מנהל מלאי יכול לאשר.',
    ),
    description: AdminLocalizedText(
      en: 'Non–inventory managers see the Request button only when this is true. Inventory managers use Accept on Requested movements. The inventory movements screen stays available from Management regardless.',
      es: 'Los usuarios sin rol de gestor de inventario solo ven el botón Solicitar si esto está activo. Los gestores usan Aceptar en movimientos Solicitados. La pantalla de movimientos sigue en Gestión.',
      he: 'משתמשים שאינם מנהלי מלאי רואים את כפתור הבקשה רק כשזה מופעל. מנהלי מלאי מאשרים תנועות במצב "מבוקש". מסך התנועות נשאר תחת ניהול.',
    ),
    group: AdministrationGroups.inventoryCounting,
    order: AdministrationGroupOrder.inventoryCounting,
  ),
};

/// Aliases for legacy/variant administration names coming from backend.
/// Some deployments include prefixes like "POS" or different spacing/casing.
const Map<String, String> _administrationNameAliases = {
  // Money/Payments counting end-day (legacy POS-prefixed variants)
  'PosmoneyCountingEndDay': moneyCountingEndDayKey,
  'Posmoney Counting End Day': moneyCountingEndDayKey,
  'POSMoneyCountingEndDay': moneyCountingEndDayKey,
  'PospaymentsCountingEndDay': paymentsCountingEndDayKey,
  'Pospayments Counting End Day': paymentsCountingEndDayKey,
  'POSPaymentsCountingEndDay': paymentsCountingEndDayKey,
};

class AdministrationMetadata {
  const AdministrationMetadata._();

  static const String defaultGroupName = 'other';
  static const int defaultGroupOrder = AdministrationGroupOrder.other;

  static AdministrationMeta? getAdministrationMetaData(String name) {
    final trimmed = name.trim();
    final direct = _administrationMetadata[trimmed];
    if (direct != null) return direct;

    // Try alias resolution (case-insensitive match)
    final lower = trimmed.toLowerCase();
    for (final entry in _administrationNameAliases.entries) {
      if (entry.key.toLowerCase() == lower) {
        return _administrationMetadata[entry.value];
      }
    }

    return null;
  }

  static String label(BuildContext context, String name) {
    final meta = getAdministrationMetaData(name);
    if (meta != null) {
      return meta.label.resolveLang(context);
    }
    return _titleCase(name);
  }

  static String? tooltip(BuildContext context, String name) {
    final meta = getAdministrationMetaData(name);
    return meta?.tooltip.resolveLang(context);
  }

  static String? description(BuildContext context, String name) {
    final meta = getAdministrationMetaData(name);
    return meta?.description.resolveLang(context);
  }

  static String? hoverMessage(BuildContext context, String name) {
    final meta = getAdministrationMetaData(name);
    if (meta == null) {
      return label(context, name);
    }

    final tooltip = meta.tooltip.resolveLang(context).trim();
    if (tooltip.isNotEmpty) return tooltip;

    final description = meta.description.resolveLang(context).trim();
    if (description.isNotEmpty) return description;

    return label(context, name);
  }

  static String groupKey(String name) {
    final meta = getAdministrationMetaData(name);
    return meta?.group ?? defaultGroupName;
  }

  static int groupOrderFor(String name) {
    final meta = getAdministrationMetaData(name);
    return meta?.order ?? defaultGroupOrder;
  }

  static String groupLabel(BuildContext context, String nameOrGroupKey) {
    if (_groupLabels.containsKey(nameOrGroupKey)) {
      return _groupLabels[nameOrGroupKey]!.resolveLang(context);
    }

    final group = groupKey(nameOrGroupKey);
    final localized = _groupLabels[group] ?? _groupLabels[defaultGroupName]!;
    return localized.resolveLang(context);
  }

  static List<String> orderedGroupKeys(Iterable<String> names) {
    final keys = <String, int>{};
    for (final name in names) {
      final key = groupKey(name);
      final order = _groupLabels.containsKey(key)
          ? (getAdministrationMetaData(name)?.order ?? defaultGroupOrder)
          : defaultGroupOrder;
      if (!keys.containsKey(key) || order < (keys[key] ?? defaultGroupOrder)) {
        keys[key] = order;
      }
    }
    final entries = keys.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return entries.map((e) => e.key).toList();
  }

  static String _titleCase(String raw) {
    final sanitized = raw.replaceAll(RegExp(r'[_\s]+'), ' ').trim();
    if (sanitized.isEmpty) return raw;
    final withSpaces = sanitized.replaceAllMapped(
      RegExp(r'(?<=[a-z])(?=[A-Z])'),
      (match) => ' ',
    );
    return withSpaces
        .split(' ')
        .where((element) => element.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }
}
