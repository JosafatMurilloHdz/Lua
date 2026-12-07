/// Catálogo clínico visual de los 12 tipos de fluidos cervicales y sangrados (PLAN_MAESTRO_LUA.md §5).
enum FluidAlertSeverity {
  normal,
  fertilePeak,
  watch,
  medicalAlert,
  priorityAlert,
}

class FluidCatalogItem {
  const FluidCatalogItem({
    required this.id,
    required this.title,
    required this.dbCategory,
    required this.isBleeding,
    required this.appearanceTexture,
    required this.bodyMeaning,
    required this.suggestedAction,
    required this.severity,
    required this.primaryHex,
    required this.accentHex,
    required this.svgIcon,
  });

  final String id;
  final String title;
  final String dbCategory;
  final bool isBleeding;
  final String appearanceTexture;
  final String bodyMeaning;
  final String suggestedAction;
  final FluidAlertSeverity severity;
  final int primaryHex;
  final int accentHex;
  final String svgIcon;
}

String _dropletSvg({
  required String fill,
  required String stroke,
  String extra = '',
}) {
  return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
  <circle cx="32" cy="32" r="30" fill="$fill" fill-opacity="0.16" />
  <path d="M32 10 C32 10 49 28 49 40 C49 49.4 41.4 56 32 56 C22.6 56 15 49.4 15 40 C15 28 32 10 32 10 Z"
        fill="$fill" stroke="$stroke" stroke-width="2.5" />
  <path d="M26 32 C24 37 24 43 28 47" stroke="#FFFFFF" stroke-width="2.5" stroke-linecap="round" fill="none" opacity="0.6" />
  $extra
</svg>
''';
}

final List<FluidCatalogItem> kFluidsCatalog = [
  FluidCatalogItem(
    id: 'seco',
    title: 'Seco o casi ausente',
    dbCategory: 'seco',
    isBleeding: false,
    appearanceTexture: 'Sin humedad apreciable en la ropa interior.',
    bodyMeaning:
        'Habitual justo en los días posteriores a terminar la menstruación o antes de que inicie el siguiente periodo.',
    suggestedAction: 'Estado fisiológico normal; baja probabilidad de fertilidad.',
    severity: FluidAlertSeverity.normal,
    primaryHex: 0xFFE6DDD6,
    accentHex: 0xFF8C7A6B,
    svgIcon: _dropletSvg(
      fill: '#EFE8E1',
      stroke: '#8C7A6B',
      extra: '<line x1="20" y1="48" x2="44" y2="24" stroke="#8C7A6B" stroke-width="2.2" stroke-dasharray="4 3"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'pegajoso',
    title: 'Pegajoso o pastoso',
    dbCategory: 'pegajoso',
    isBleeding: false,
    appearanceTexture:
        'Blanco o ligeramente amarillento al secarse, denso, se rompe fácil entre los dedos.',
    bodyMeaning:
        'Fase folicular temprana o cierre de la ventana fértil; dificulta el paso de espermatozoides.',
    suggestedAction: 'Fertilidad baja; etapa de transición normal.',
    severity: FluidAlertSeverity.normal,
    primaryHex: 0xFFF2ECE1,
    accentHex: 0xFF9C8B6E,
    svgIcon: _dropletSvg(
      fill: '#F3EDE2',
      stroke: '#9C8B6E',
      extra: '<circle cx="33" cy="39" r="3" fill="#9C8B6E" opacity="0.45"/><circle cx="38" cy="44" r="2.2" fill="#9C8B6E" opacity="0.45"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'cremoso',
    title: 'Cremoso (tipo loción)',
    dbCategory: 'cremoso',
    isBleeding: false,
    appearanceTexture: 'Blanco suave o marfil, húmedo, homogéneo y sin mal olor.',
    bodyMeaning:
        'El estrógeno está subiendo y el cuello uterino comienza a hidratarse; también es muy común en la fase lútea o inicio de embarazo.',
    suggestedAction: 'Fertilidad en ascenso moderado o fase lútea normal.',
    severity: FluidAlertSeverity.normal,
    primaryHex: 0xFFFFF8E8,
    accentHex: 0xFFC29B48,
    svgIcon: _dropletSvg(
      fill: '#FFF6DE',
      stroke: '#B5892E',
      extra: '<path d="M23 41 Q32 36 41 41" stroke="#B5892E" stroke-width="2" fill="none" opacity="0.5"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'acuoso',
    title: 'Acuoso y transparente',
    dbCategory: 'acuoso',
    isBleeding: false,
    appearanceTexture:
        'Líquido claro que puede dejar sensación de humedad repentina en la ropa interior.',
    bodyMeaning: 'Alta actividad estrogénica; la ovulación está muy próxima.',
    suggestedAction:
        'Fertilidad alta; Lúa abre o extiende tu ventana fértil si aún no estaba marcada.',
    severity: FluidAlertSeverity.fertilePeak,
    primaryHex: 0xFFD7F5F1,
    accentHex: 0xFF0D6E6B,
    svgIcon: _dropletSvg(
      fill: '#9CEAE1',
      stroke: '#0D6E6B',
      extra: '<circle cx="46" cy="18" r="4" fill="#2EC4B6"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'clara_huevo',
    title: 'Elástico “clara de huevo”',
    dbCategory: 'clara_huevo',
    isBleeding: false,
    appearanceTexture:
        'Transparente o con vetas muy claras, resbaladizo y capaz de estirarse varios centímetros entre dos dedos sin romperse.',
    bodyMeaning:
        'Flujo fértil máximo. Nutre, alcaliniza y guía a los espermatozoides hacia el útero.',
    suggestedAction:
        'Indicador directo de días pico de ovulación y máxima probabilidad de embarazo.',
    severity: FluidAlertSeverity.fertilePeak,
    primaryHex: 0xFFE6DAFC,
    accentHex: 0xFF532E9E,
    svgIcon: _dropletSvg(
      fill: '#B6F0E8',
      stroke: '#532E9E',
      extra: '<path d="M27 36 Q32 49 37 36" stroke="#532E9E" stroke-width="2.2" fill="none"/><circle cx="48" cy="18" r="4.5" fill="#845EC2"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'rojo_brillante',
    title: 'Sangrado rojo brillante',
    dbCategory: 'rojo_brillante',
    isBleeding: true,
    appearanceTexture: 'Fluido rojo vivo, de ligero a abundante.',
    bodyMeaning:
        'Sangre fresca que fluye con rapidez del útero; típico de los primeros dos o tres días del periodo.',
    suggestedAction: 'Registro normal de menstruación activa.',
    severity: FluidAlertSeverity.normal,
    primaryHex: 0xFFFF6B81,
    accentHex: 0xFFB82035,
    svgIcon: _dropletSvg(fill: '#FF5C77', stroke: '#B82035'),
  ),
  FluidCatalogItem(
    id: 'rojo_oscuro',
    title: 'Sangrado rojo oscuro o con pequeños coágulos',
    dbCategory: 'rojo_oscuro',
    isBleeding: true,
    appearanceTexture:
        'Tono cereza oscuro o vino; coágulos menores al tamaño de una moneda pequeña en días abundantes.',
    bodyMeaning:
        'Sangre que permaneció un poco más de tiempo en el útero antes de salir, frecuente al despertar por la mañana.',
    suggestedAction:
        'Normal si es ocasional; si los coágulos son muy grandes y constantes, activa aviso de vigilancia.',
    severity: FluidAlertSeverity.watch,
    primaryHex: 0xFF9E1B32,
    accentHex: 0xFF6B0F20,
    svgIcon: _dropletSvg(
      fill: '#9E1B32',
      stroke: '#5C0D1B',
      extra: '<circle cx="36" cy="43" r="4" fill="#5C0D1B" opacity="0.65"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'marron_oxidado',
    title: 'Marrón u oxidado',
    dbCategory: 'marron_oxidado',
    isBleeding: true,
    appearanceTexture: 'Café claro u oscuro, textura más densa o escasa.',
    bodyMeaning:
        'Sangre antigua que tardó más en salir y se oxidó al contacto con el aire; muy común al inicio o en los últimos días del periodo.',
    suggestedAction: 'Normal al abrir o cerrar la menstruación.',
    severity: FluidAlertSeverity.normal,
    primaryHex: 0xFF8D5B4C,
    accentHex: 0xFF5A372D,
    svgIcon: _dropletSvg(fill: '#8D5B4C', stroke: '#5A372D'),
  ),
  FluidCatalogItem(
    id: 'rosado_spotting',
    title: 'Manchado rosado leve (spotting)',
    dbCategory: 'rosado_spotting',
    isBleeding: true,
    appearanceTexture: 'Gotas rosadas diluidas con flujo cervical fuera de los días de regla.',
    bodyMeaning:
        'Puede deberse al pequeño descenso hormonal de la ovulación, a sangrado de implantación o a sensibilidad cervical tras relaciones.',
    suggestedAction:
        'Se registra aparte del periodo; si se repite con frecuencia, sugiere comentarlo en revisión médica.',
    severity: FluidAlertSeverity.watch,
    primaryHex: 0xFFFFB8C6,
    accentHex: 0xFFB82035,
    svgIcon: _dropletSvg(
      fill: '#FFC4D0',
      stroke: '#C94760',
      extra: '<circle cx="47" cy="47" r="4" fill="#FF9EB1"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'blanco_grumoso',
    title: 'Blanco grumoso espeso (tipo requesón)',
    dbCategory: 'anomalo',
    isBleeding: false,
    appearanceTexture:
        'Blanco denso y cortado, casi siempre acompañado de picazón, enrojecimiento o ardor vulvar.',
    bodyMeaning:
        'Signo frecuente de candidiasis vaginal (crecimiento excesivo del hongo Candida, común tras antibióticos, humedad o estrés).',
    suggestedAction:
        'Alerta de cuidado: evita la automedicación y las duchas vaginales; consulta a ginecología para el tratamiento antimicótico adecuado.',
    severity: FluidAlertSeverity.medicalAlert,
    primaryHex: 0xFFFDF8EE,
    accentHex: 0xFFB45309,
    svgIcon: _dropletSvg(
      fill: '#FAF3E0',
      stroke: '#B45309',
      extra: '<circle cx="29" cy="39" r="3.2" fill="#B45309" opacity="0.55"/><circle cx="37" cy="36" r="2.6" fill="#B45309" opacity="0.55"/><circle cx="35" cy="46" r="3" fill="#B45309" opacity="0.55"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'grisaceo_olor',
    title: 'Grisáceo homogéneo con olor fuerte',
    dbCategory: 'anomalo',
    isBleeding: false,
    appearanceTexture:
        'Blanco-grisáceo acuoso con olor penetrante (similar a pescado, más notorio tras relaciones).',
    bodyMeaning:
        'Signo característico de vaginosis bacteriana por desequilibrio del pH y la flora de lactobacilos.',
    suggestedAction:
        'Alerta médica: requiere valoración profesional para tratamiento específico que restaure el equilibrio bacteriano.',
    severity: FluidAlertSeverity.medicalAlert,
    primaryHex: 0xFFC5CCD4,
    accentHex: 0xFF475569,
    svgIcon: _dropletSvg(
      fill: '#C5CCD4',
      stroke: '#475569',
      extra: '<path d="M48 16 Q52 20 48 24" stroke="#B45309" stroke-width="2.4" fill="none"/>',
    ),
  ),
  FluidCatalogItem(
    id: 'amarillo_verdoso',
    title: 'Amarillo intenso o verdoso espumoso',
    dbCategory: 'anomalo',
    isBleeding: false,
    appearanceTexture: 'Color amarillo-verdoso, mal olor e irritación o molestia al orinar.',
    bodyMeaning:
        'Posible proceso infeccioso vaginal o cervical que requiere atención profesional pronta.',
    suggestedAction:
        'Alerta prioritaria: recomendación directa de agendar consulta ginecológica.',
    severity: FluidAlertSeverity.priorityAlert,
    primaryHex: 0xFFC8E067,
    accentHex: 0xFF991B1B,
    svgIcon: _dropletSvg(
      fill: '#C5DC63',
      stroke: '#991B1B',
      extra: '<circle cx="30" cy="42" r="2.5" fill="#FFFFFF" opacity="0.8"/><circle cx="37" cy="38" r="2" fill="#FFFFFF" opacity="0.8"/><circle cx="48" cy="16" r="5" fill="#DC2626"/>',
    ),
  ),
];
