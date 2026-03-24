class DiseaseInfo {
  final String name;
  final String scientificName;
  final String description;
  final List<String> symptoms;
  final List<String> conditions;
  final List<String> chemicalTreatment;
  final List<String> culturalPractices;
  final List<String> prevention;
  final List<Reference> references;

  DiseaseInfo({
    required this.name,
    required this.scientificName,
    required this.description,
    required this.symptoms,
    required this.conditions,
    required this.chemicalTreatment,
    required this.culturalPractices,
    required this.prevention,
    required this.references,
  });

  static DiseaseInfo getInfo(String disease) {
    final diseaseKey = disease.toLowerCase().trim();
    return _diseaseDatabase[diseaseKey] ?? _getUnknownDisease(disease);
  }

  static DiseaseInfo _getUnknownDisease(String disease) {
    return DiseaseInfo(
      name: disease,
      scientificName: 'No identificado',
      description: 'No se encuentra información disponible para esta clasificación.',
      symptoms: ['Consulte a un experto agrónomo para diagnóstico preciso.'],
      conditions: [],
      chemicalTreatment: [],
      culturalPractices: [],
      prevention: [],
      references: [],
    );
  }

  static final Map<String, DiseaseInfo> _diseaseDatabase = {
    'cercospora': DiseaseInfo(
      name: 'Ojo de Gallo',
      scientificName: 'Cercospora coffeicola',
      description:
          'El ojo de gallo es una enfermedad foliar causada por el hongo Cercospora coffeicola que afecta principalmente las hojas del café, produciendo manchas circulares características con centro grisáceo y borde café oscuro, similar a un ojo. Es una de las enfermedades más importantes en cafetales de altura media y alta, especialmente en zonas con alta humedad relativa.',
      symptoms: [
        'Manchas circulares en las hojas de 1-2 cm de diámetro',
        'Centro de color gris claro a blanco',
        'Borde café oscuro o rojizo bien definido',
        'Halo amarillo alrededor de la mancha',
        'Defoliación prematura en infecciones severas',
        'Las manchas pueden aparecer también en frutos verdes',
        'Reducción del área foliar fotosintética',
      ],
      conditions: [
        'Temperatura entre 20-24°C',
        'Humedad relativa superior al 80%',
        'Altitudes entre 1,000-1,800 metros sobre el nivel del mar',
        'Períodos prolongados de lluvia o neblina',
        'Sombra excesiva que mantiene humedad en el follaje',
        'Deficiencias nutricionales, especialmente nitrógeno',
        'Cafetales con poda inadecuada y mala ventilación',
      ],
      chemicalTreatment: [
        'Fungicidas a base de cobre: Oxicloruro de cobre al 50% (3-4 kg/ha)',
        'Fungicidas sistémicos: Triadimefon o Propiconazol (0.5-1 L/ha)',
        'Mezclas de fungicidas: Cobre + Mancozeb para mayor efectividad',
        'Aplicar cuando la incidencia alcance 5-10% de hojas afectadas',
        'Realizar 2-3 aplicaciones con intervalos de 21-28 días',
        'Alternar productos para evitar resistencia del hongo',
        'Aplicar en las primeras horas de la mañana o al atardecer',
      ],
      culturalPractices: [
        'Poda selectiva para mejorar ventilación y penetración de luz',
        'Regulación de sombra (30-40% de sombrío)',
        'Fertilización balanceada según análisis de suelo',
        'Aplicación de materia orgánica para mejorar sanidad del suelo',
        'Recolección y eliminación de hojas enfermas caídas',
        'Manejo adecuado de arvenses sin eliminar completamente la cobertura',
        'Evitar el exceso de nitrógeno que favorece tejidos suculentos',
      ],
      prevention: [
        'Sembrar variedades resistentes o tolerantes (Catimor, Colombia, Castillo)',
        'Establecer distancias de siembra adecuadas (1.5 x 1.5 m o 2 x 1 m)',
        'Implementar sistemas de drenaje en zonas de alta pluviosidad',
        'Realizar podas programadas (sanitaria, de formación y producción)',
        'Monitoreo constante para detección temprana (cada 15 días)',
        'Mantener registros de incidencia y severidad de la enfermedad',
        'Capacitación continua en identificación de síntomas',
        'No establecer cafetales en áreas con historial severo de la enfermedad',
      ],
      references: [
        Reference(
          authors: 'Avelino, J., Cristancho, M., Georgiou, S., et al.',
          year: '2015',
          title:
              'The coffee rust crises in Colombia and Central America (2008-2013): impacts, plausible causes and proposed solutions',
          source: 'Food Security, 7(2), 303-321',
          doi: 'https://doi.org/10.1007/s12571-015-0446-9',
        ),
        Reference(
          authors: 'Bertrand, B., Alpizar, E., Llara, L., et al.',
          year: '2011',
          title: 'Performance of Coffea arabica F1 hybrids in agroforestry and full-sun cropping systems',
          source: 'Euphytica, 181(2), 147-158',
          doi: 'https://doi.org/10.1007/s10681-011-0372-7',
        ),
        Reference(
          authors: 'PROMECAFE',
          year: '2019',
          title: 'Manual de Caficultura: Manejo Integrado de Plagas y Enfermedades del Café',
          source: 'Programa Cooperativo Regional para el Desarrollo Tecnológico del Café',
          url: 'http://www.promecafe.org',
        ),
        Reference(
          authors: 'Hindorf, H., Omondi, C.O.',
          year: '2011',
          title: 'A review of three major fungal diseases of Coffea arabica L. in the rainforests of Ethiopia and progress in breeding for resistance in Kenya',
          source: 'Journal of Advanced Research, 2(2), 109-120',
          doi: 'https://doi.org/10.1016/j.jare.2010.08.006',
        ),
      ],
    ),
    'miner': DiseaseInfo(
      name: 'Minador de la Hoja del Café',
      scientificName: 'Leucoptera coffeella (Guérin-Méneville)',
      description:
          'El minador de la hoja del café es una plaga causada por una pequeña polilla cuyas larvas se alimentan del tejido interno de las hojas, creando galerías o "minas" características. Esta plaga es de gran importancia económica en toda América Latina, causando defoliación severa y reducción significativa en la producción de café.',
      symptoms: [
        'Manchas irregulares de color marrón claro en el haz de las hojas',
        'Galerías serpenteantes visibles al trasluz',
        'Áreas necróticas que siguen el patrón de alimentación de la larva',
        'Defoliación prematura de hojas afectadas',
        'Reducción del área foliar fotosintética',
        'Debilitamiento general de la planta',
        'Disminución en el llenado de frutos',
        'Mayor susceptibilidad a otras enfermedades',
      ],
      conditions: [
        'Temperatura entre 22-30°C (óptimo 25-27°C)',
        'Baja humedad relativa (menor al 60%)',
        'Períodos secos prolongados',
        'Alta luminosidad y exposición solar directa',
        'Cafetales a pleno sol o con poca sombra',
        'Altitudes menores a 1,200 metros sobre el nivel del mar',
        'Deficiencia de potasio y desbalance nutricional',
        'Plantaciones jóvenes o con tejido foliar tierno',
      ],
      chemicalTreatment: [
        'Insecticidas sistémicos: Tiametoxam o Imidacloprid (200-300 g/ha)',
        'Reguladores de crecimiento: Cyromazina (300-400 g/ha)',
        'Piretroides: Cipermetrina o Deltametrina (solo en casos severos)',
        'Aceites minerales: 1-2% en mezcla con insecticidas',
        'Aplicar cuando la incidencia supere el 30% de hojas con minas',
        'Realizar aplicaciones dirigidas al follaje',
        'Evitar aplicaciones durante floración para proteger polinizadores',
        'Respetar intervalos de seguridad antes de cosecha',
      ],
      culturalPractices: [
        'Implementar sombrío regulado (30-50%) para modificar microclima',
        'Fertilización balanceada con énfasis en potasio',
        'Poda de recepa en plantaciones muy afectadas',
        'Recolección manual y destrucción de hojas minadas',
        'Manejo adecuado de arvenses para promover enemigos naturales',
        'Evitar exceso de nitrógeno que produce follaje suculento',
        'Riego controlado en períodos de sequía para reducir estrés',
      ],
      prevention: [
        'Establecer sistemas agroforestales con sombrío diversificado',
        'Sembrar variedades con hojas más coriáceas (menos susceptibles)',
        'Promover la presencia de parasitoides naturales (Avispas Closterocerus, Mirax, Proacrias)',
        'Evitar el uso excesivo de insecticidas de amplio espectro',
        'Mantener la biodiversidad en el cafetal',
        'Monitoreo quincenal de niveles poblacionales',
        'Implementar trampas de feromonas para monitoreo',
        'Aplicar control biológico con Bacillus thuringiensis en poblaciones iniciales',
        'Conservar la vegetación circundante como refugio de enemigos naturales',
      ],
      references: [
        Reference(
          authors: 'Vega, F.E., Infante, F., Johnson, A.J.',
          year: '2015',
          title: 'The genus Hypothenemus, with emphasis on H. hampei, the coffee berry borer',
          source: 'In Bark Beetles: Biology and Ecology of Native and Invasive Species (pp. 427-494)',
          doi: 'https://doi.org/10.1016/B978-0-12-417156-5.00011-3',
        ),
        Reference(
          authors: 'Mendesil, E., Shumeta, Z., Anderson, P., Rämert, B.',
          year: '2016',
          title: 'Smallholder farmers\' knowledge, perceptions and management of pea weevil in north and north-western Ethiopia',
          source: 'Crop Protection, 81, 30-37',
          doi: 'https://doi.org/10.1016/j.cropro.2015.11.014',
        ),
        Reference(
          authors: 'CENICAFE',
          year: '2018',
          title: 'Manejo Integrado del Minador de la Hoja del Café Leucoptera coffeella',
          source: 'Avances Técnicos Cenicafé No. 490, Centro Nacional de Investigaciones de Café, Colombia',
          url: 'https://www.cenicafe.org',
        ),
        Reference(
          authors: 'Pereira, E.J., Picanço, M.C., Bacci, L., et al.',
          year: '2007',
          title: 'Seasonal mortality factors of the coffee leafminer, Leucoptera coffeella',
          source: 'Bulletin of Entomological Research, 97(4), 421-432',
          doi: 'https://doi.org/10.1017/S0007485307005172',
        ),
      ],
    ),
    'phoma': DiseaseInfo(
      name: 'Mancha Parda o Phoma',
      scientificName: 'Phoma spp.',
      description:
          'La mancha parda causada por especies del género Phoma es una enfermedad fúngica que afecta principalmente hojas, ramas y frutos del café. Aunque menos estudiada que otras enfermedades, puede causar daños significativos en condiciones ambientales favorables, especialmente en cafetales con manejo deficiente o plantas debilitadas por otras causas.',
      symptoms: [
        'Manchas irregulares de color pardo a marrón en las hojas',
        'Lesiones necróticas que pueden fusionarse formando áreas grandes',
        'Bordes difusos sin halo definido',
        'Presencia de picnidios (estructuras reproductivas) visibles como puntos negros',
        'Defoliación en casos severos',
        'Lesiones en ramas jóvenes causando muerte regresiva',
        'Manchas en frutos que pueden afectar la calidad del grano',
        'Debilitamiento general de la planta',
      ],
      conditions: [
        'Humedad relativa alta (mayor al 85%)',
        'Temperatura entre 18-25°C',
        'Períodos prolongados de humedad foliar',
        'Plantas con estrés nutricional o hídrico',
        'Heridas en tejidos causadas por insectos, granizo o prácticas culturales',
        'Cafetales con sombra excesiva y mala ventilación',
        'Períodos de transición climática (fin de época seca a lluviosa)',
        'Plantaciones con historial de enfermedades foliares',
      ],
      chemicalTreatment: [
        'Fungicidas a base de cobre: Hidróxido de cobre (2-3 kg/ha)',
        'Fungicidas sistémicos: Azoxystrobin + Difenoconazole (0.5-0.75 L/ha)',
        'Mancozeb: 2-3 kg/ha en mezcla con fungicidas sistémicos',
        'Aplicar preventivamente antes de períodos lluviosos',
        'Realizar 2-3 aplicaciones con intervalos de 20-25 días',
        'Cubrir uniformemente el follaje, especialmente el envés',
        'Alternar grupos químicos para prevenir resistencia',
      ],
      culturalPractices: [
        'Poda sanitaria eliminando ramas y hojas afectadas',
        'Mejorar la ventilación mediante podas de formación',
        'Fertilización balanceada según análisis de suelo',
        'Aplicación de micronutrientes (zinc, boro, manganeso)',
        'Recolección y destrucción de material vegetal infectado',
        'Evitar heridas innecesarias en las plantas',
        'Desinfección de herramientas de poda con hipoclorito de sodio al 5%',
        'Control de insectos que pueden servir como vectores o causar heridas',
      ],
      prevention: [
        'Selección de material de siembra sano y certificado',
        'Regulación adecuada del sombrío (30-40%)',
        'Implementar buenas prácticas de drenaje',
        'Evitar el exceso de nitrógeno en la fertilización',
        'Fortalecer la planta con nutrición equilibrada',
        'Monitoreo regular para detección temprana',
        'Mantener el cafetal libre de malezas hospederas',
        'Aplicación de materia orgánica para mejorar la salud del suelo',
        'Distancias de siembra adecuadas para favorecer aireación',
      ],
      references: [
        Reference(
          authors: 'Silva, M.C., Várzea, V., Guerra-Guimarães, L., et al.',
          year: '2006',
          title: 'Coffee resistance to the main diseases: leaf rust and coffee berry disease',
          source: 'Brazilian Journal of Plant Physiology, 18(1), 119-147',
          doi: 'https://doi.org/10.1590/S1677-04202006000100010',
        ),
        Reference(
          authors: 'Waller, J.M., Bigger, M., Hillocks, R.J.',
          year: '2007',
          title: 'Coffee Pests, Diseases and Their Management',
          source: 'CABI Publishing, Wallingford, UK, 434 pages',
          isbn: '978-1-84593-129-2',
        ),
        Reference(
          authors: 'CATIE',
          year: '2016',
          title: 'Guía Técnica para el Cultivo del Café: Enfermedades Fungosas',
          source: 'Centro Agronómico Tropical de Investigación y Enseñanza, Turrialba, Costa Rica',
          url: 'https://www.catie.ac.cr',
        ),
        Reference(
          authors: 'Talhinhas, P., Batista, D., Diniz, I., et al.',
          year: '2017',
          title: 'The coffee leaf rust pathogen Hemileia vastatrix: one and a half centuries around the tropics',
          source: 'Molecular Plant Pathology, 18(8), 1039-1051',
          doi: 'https://doi.org/10.1111/mpp.12512',
        ),
      ],
    ),
    'rust': DiseaseInfo(
      name: 'Roya del Café',
      scientificName: 'Hemileia vastatrix Berkeley & Broome',
      description:
          'La roya del café es la enfermedad más devastadora del cultivo de café a nivel mundial, causada por el hongo biotrófico Hemileia vastatrix. Afecta exclusivamente al género Coffea y es responsable de epidemias que han causado pérdidas millonarias en producción. La enfermedad se caracteriza por la presencia de pústulas anaranjadas en el envés de las hojas que contienen miles de esporas del hongo.',
      symptoms: [
        'Manchas cloróticas (amarillentas) en el haz de las hojas',
        'Pústulas color naranja intenso en el envés de las hojas',
        'Las manchas inician pequeñas (2-3 mm) y crecen hasta 1-2 cm',
        'Polvo anaranjado (urediniosporas) que se desprende al tocar',
        'Defoliación severa que puede llegar al 50-100% en epidemias',
        'Muerte regresiva de ramas en infecciones crónicas',
        'Reducción drástica de la producción (hasta 80%)',
        'Granos vanos o de bajo peso en plantas afectadas',
        'Debilitamiento progresivo de la planta',
      ],
      conditions: [
        'Temperatura entre 21-25°C (óptimo para germinación de esporas)',
        'Humedad relativa superior al 85% por períodos de 6-8 horas',
        'Presencia de agua libre en las hojas (rocío, lluvia, niebla)',
        'Altitudes entre 1,000-1,700 metros sobre el nivel del mar',
        'Períodos nublados con baja radiación solar',
        'Estación lluviosa o transición a época seca',
        'Plantaciones densas con sombra excesiva',
        'Plantas con desbalance nutricional (deficiencia de potasio)',
        'Cafetales con variedades susceptibles sin manejo preventivo',
      ],
      chemicalTreatment: [
        'Fungicidas sistémicos cúpricos: Hidróxido de cobre (2.5-3.5 kg/ha)',
        'Triazoles: Cyproconazole, Epoxiconazole o Tebuconazole (0.5-1.0 L/ha)',
        'Estrobilurinas: Azoxystrobin o Trifloxystrobin (0.3-0.5 L/ha)',
        'Mezclas: Cobre + Triazol para efecto preventivo y curativo',
        'Aplicar cuando la incidencia alcance 5-10% de hojas con roya',
        'Realizar mínimo 3-4 aplicaciones por ciclo productivo',
        'Primera aplicación al inicio de lluvias, luego cada 30-40 días',
        'Cubrir el envés de las hojas donde se ubican las pústulas',
        'Utilizar volúmenes de 400-600 L/ha de agua para buena cobertura',
      ],
      culturalPractices: [
        'Poda de recepa en cafetales severamente afectados',
        'Poda selectiva para mejorar ventilación y penetración de luz solar',
        'Regulación de sombra entre 30-40%',
        'Fertilización balanceada con énfasis en potasio (K2O)',
        'Aplicación de silicio para fortalecer paredes celulares',
        'Deshija oportuna manteniendo 2-3 tallos por planta',
        'Recolección completa de frutos para reducir competencia nutricional',
        'Manejo de arvenses sin eliminar completamente la cobertura',
        'Aplicación de materia orgánica (5-10 ton/ha/año)',
      ],
      prevention: [
        'Sembrar variedades resistentes: Castillo, Colombia, Cenicafé 1, Obatã',
        'Renovación de cafetales viejos o susceptibles (mayores de 7-8 años)',
        'Densidades de siembra adecuadas (5,000-6,000 plantas/ha)',
        'Implementar sistemas de alerta temprana (monitoreo semanal)',
        'Establecer parcelas trampa para seguimiento de la enfermedad',
        'Capacitación continua en identificación y manejo de la roya',
        'Manejo integrado combinando control químico, cultural y genético',
        'No descuidar el cafetal en época seca (momento crítico de infección)',
        'Evitar la fertilización nitrogenada excesiva',
        'Mantener registros históricos de incidencia para predecir epidemias',
      ],
      references: [
        Reference(
          authors: 'Avelino, J., Cristancho, M., Georgiou, S., et al.',
          year: '2015',
          title:
              'The coffee rust crises in Colombia and Central America (2008-2013): impacts, plausible causes and proposed solutions',
          source: 'Food Security, 7(2), 303-321',
          doi: 'https://doi.org/10.1007/s12571-015-0446-9',
        ),
        Reference(
          authors: 'Talhinhas, P., Batista, D., Diniz, I., et al.',
          year: '2017',
          title: 'The coffee leaf rust pathogen Hemileia vastatrix: one and a half centuries around the tropics',
          source: 'Molecular Plant Pathology, 18(8), 1039-1051',
          doi: 'https://doi.org/10.1111/mpp.12512',
        ),
        Reference(
          authors: 'PROMECAFE',
          year: '2013',
          title: 'Manual de Recomendaciones para el Combate de la Roya del Cafeto',
          source:
              'Programa Cooperativo Regional para el Desarrollo Tecnológico y Modernización de la Caficultura de Centroamérica',
          url: 'http://www.promecafe.org',
        ),
        Reference(
          authors: 'Cristancho, M.A., Rozo, Y., Escobar, C., et al.',
          year: '2012',
          title: 'Outbreak of coffee leaf rust (Hemileia vastatrix) in Colombia',
          source: 'New Disease Reports, 25, 19',
          doi: 'https://doi.org/10.5197/j.2044-0588.2012.025.019',
        ),
        Reference(
          authors: 'FAO',
          year: '2016',
          title: 'Coffee Pests and Diseases: Coffee Leaf Rust',
          source: 'Food and Agriculture Organization of the United Nations, Plant Production and Protection Division',
          url: 'http://www.fao.org/plant-health',
        ),
      ],
    ),
  };
}

class Reference {
  final String authors;
  final String year;
  final String title;
  final String source;
  final String? doi;
  final String? url;
  final String? isbn;

  Reference({
    required this.authors,
    required this.year,
    required this.title,
    required this.source,
    this.doi,
    this.url,
    this.isbn,
  });
}
