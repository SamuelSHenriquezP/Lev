import 'dart:math';
import '../domain/micro_habit.dart';

/// Base de datos clínica y somática de microhábitos de 60 segundos clasificados por emociones.
/// Cada hábito tiene un tipo de interacción dinámico que activa un widget específico.
class HabitsDatabase {
  static const List<HabitCategoryInfo> categories = [
    HabitCategoryInfo(
      name: 'Doomscrolling / Sobrecarga Digital',
      shortName: 'Pantallas',
      emoji: '📱',
      description: 'Pausas visuales, posturales y propioceptivas para cortar el bucle de dopamina rápida.',
    ),
    HabitCategoryInfo(
      name: 'Ansiedad / Ataque de Pánico / Agobio',
      shortName: 'Ansiedad',
      emoji: '🌊',
      description: 'Activación del nervio vago y anclaje sensorial para devolver el cuerpo al presente.',
    ),
    HabitCategoryInfo(
      name: 'Tristeza / Soledad / Desgano',
      shortName: 'Tristeza',
      emoji: '🕯️',
      description: 'Autocompasión somática, liberación de oxitocina y abrigo emocional sin exigencias.',
    ),
    HabitCategoryInfo(
      name: 'Frustración / Enojo / Irritabilidad',
      shortName: 'Enojo',
      emoji: '⚡',
      description: 'Descarga muscular controlada, drenaje de adrenalina y enfriamiento térmico.',
    ),
    HabitCategoryInfo(
      name: 'Insomnio / Rumiación Nocturna',
      shortName: 'Insomnio',
      emoji: '🌙',
      description: 'Pesadez ocular, soltar pensamientos en el agua y desactivación de ondas beta antes de dormir.',
    ),
    HabitCategoryInfo(
      name: 'Culpa / Autocrítica / Impostor',
      shortName: 'Autocrítica',
      emoji: '🪞',
      description: 'Defusión cognitiva de ACT, tacto C-táctil y perspectiva del amigo compasivo.',
    ),
    HabitCategoryInfo(
      name: 'Bloqueo / Procrastinación / Parálisis TDAH',
      shortName: 'Bloqueo',
      emoji: '🧱',
      description: 'Micro-paso motor de fricción cero para romper la inercia sin sobrecarga ejecutiva.',
    ),
    HabitCategoryInfo(
      name: 'Oración / Meditación Bíblica / Fe',
      shortName: 'Oración y Fe',
      emoji: '🕊️',
      description: 'Entrega de cargas al Creador, meditación en versículos de paz y renovación de la confianza.',
    ),
  ];

  static final List<MicroHabit> allHabits = [
    const MicroHabit(
      id: 'doom_01',
      title: 'La Mirada al Infinito (20-20-20)',
      levIntro: 'Tus ojos necesitan descansar de tanta luz azul. Miremos lejos juntos.',
      steps: [
        'Despega la vista de la pantalla ahora mismo.',
        'Busca el punto más lejano que veas por la ventana o tu habitación.',
        'Parpadea 5 veces muy suavemente y siente tus párpados hidratarse.',
      ],
      psychologicalBasis: 'Relajación del músculo ciliar y corte inmediato del bucle dopaminérgico visual.',
      category: 'Doomscrolling / Sobrecarga Digital',
      iconEmoji: '👁️',
      tags: ['ojos', 'pantalla', 'luz azul', 'scroll', 'visión'],
      interactionType: HabitInteractionType.eyeTracker,
    ),
    const MicroHabit(
      id: 'doom_03',
      title: 'Palming Ocular Térmico',
      levIntro: 'Vamos a darle una noche oscura y tibia a tus ojos cansados.',
      steps: [
        'Frota las palmas rápidamente hasta sentir calor agradable.',
        'Coloca las palmas ahuecadas sobre tus ojos cerrados sin presionar.',
        'Respira en esa oscuridad cálida durante 40 segundos, soltando el ceño.',
      ],
      psychologicalBasis: 'Desactivación de fotorreceptores hiperestimulados y vasodilatación ocular.',
      category: 'Doomscrolling / Sobrecarga Digital',
      iconEmoji: '🤲',
      tags: ['ojos', 'oscuridad', 'calor', 'manos', 'descanso'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'doom_04',
      title: 'Apertura de Pecho Anti-Encorvamiento',
      levIntro: 'Tu cuerpo se dobló mirando el móvil. Abramos espacio para tus pulmones.',
      steps: [
        'Entrelaza los dedos detrás de tu nuca o espalda baja.',
        'Lleva los codos hacia atrás abriendo el pecho hacia arriba.',
        'Toma 3 respiraciones profundas sintiendo tu diafragma estirarse.',
      ],
      psychologicalBasis: 'Inversión de postura de sumisión digital y descompresión del nervio frénico.',
      category: 'Doomscrolling / Sobrecarga Digital',
      iconEmoji: '🌿',
      tags: ['postura', 'cuello', 'pecho', 'espalda', 'estiramiento'],
      interactionType: HabitInteractionType.breathGuided,
    ),
    const MicroHabit(
      id: 'anx_01',
      title: 'El Suspiro Fisiológico Guiado',
      levIntro: 'Vamos a calmar tu sistema nervioso en 3 respiraciones exactas.',
      steps: [
        'Inhala profundo por la nariz (2 segundos).',
        'Inhala un extra de aire encima sin soltar (1 segundo).',
        'Exhala todo el aire por la boca con un suspiro largo (5 segundos).',
        'Repítelo 4 veces a mi ritmo suave.',
      ],
      psychologicalBasis: 'Apertura de alvéolos colapsados y activación inmediata del nervio vago.',
      category: 'Ansiedad / Ataque de Pánico / Agobio',
      iconEmoji: '🫁',
      tags: ['respiración', 'vago', 'corazón', 'pánico', 'suspiro'],
      interactionType: HabitInteractionType.breathGuided,
    ),
    const MicroHabit(
      id: 'anx_02',
      title: 'Anclaje 3-2-1 con Lev',
      levIntro: 'Tu mente viaja al futuro, pero tú estás a salvo aquí. Busquemos juntos:',
      steps: [
        'Nombra 3 cosas que veas a tu alrededor ahora mismo.',
        'Toca 2 texturas diferentes (tu ropa, una mesa o tus dedos).',
        'Identifica 1 sonido de fondo en este instante.',
      ],
      psychologicalBasis: 'Redirección atencional de la amígdala hacia la corteza sensorial prefrontal.',
      category: 'Ansiedad / Ataque de Pánico / Agobio',
      iconEmoji: '🎯',
      tags: ['anclaje', 'sentidos', 'mente', 'presente', 'grounding'],
      interactionType: HabitInteractionType.gestureInput,
    ),
    const MicroHabit(
      id: 'anx_03',
      title: 'Mano al Esternón con Pulso Somático',
      levIntro: 'Siente la vida dentro de ti. No tienes que huir de este momento.',
      steps: [
        'Coloca la palma abierta sobre el centro de tu pecho.',
        'Aplica una presión suave pero firme, sintiendo el calor de tu piel.',
        'Sincroniza las inhalaciones con tu latido, repitiendo: "Estoy aquí, estoy a salvo".',
      ],
      psychologicalBasis: 'Biofeedback háptico del eje neurocardíaco que reduce la taquicardia por ansiedad.',
      category: 'Ansiedad / Ataque de Pánico / Agobio',
      iconEmoji: '💗',
      tags: ['pecho', 'corazón', 'tacto', 'calma', 'somática'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'anx_08',
      title: 'La Caja de 4 Tiempos (Box Breathing)',
      levIntro: 'Vamos a dibujar un cuadrado perfecto con nuestro aire.',
      steps: [
        'Inhala contando 1, 2, 3, 4.',
        'Sostén el aire lleno contando 1, 2, 3, 4.',
        'Exhala despacio contando 1, 2, 3, 4.',
        'Sostén en vacío contando 1, 2, 3, 4.',
      ],
      psychologicalBasis: 'Autorregulación neurovegetativa usada por unidades de alto rendimiento para controlar el cortisol.',
      category: 'Ansiedad / Ataque de Pánico / Agobio',
      iconEmoji: '📦',
      tags: ['caja', '4x4', 'cuadrado', 'respiración', 'control'],
      interactionType: HabitInteractionType.countingBreath,
    ),
    const MicroHabit(
      id: 'sad_01',
      title: 'El Abrazo de Presión Firme',
      levIntro: 'Hoy no tienes que ser fuerte para nadie. Yo te acompaño.',
      steps: [
        'Cruza los brazos sobre tu pecho, agarrando tus hombros con fuerza media.',
        'Aplica una presión suave y sostenida como si te arroparas a ti mismo.',
        'Cierra los ojos y haz 3 respiraciones lentas sintiendo tu propio calor.',
      ],
      psychologicalBasis: 'Estimulación propioceptiva profunda y liberación de oxitocina mediante autocompasión táctil.',
      category: 'Tristeza / Soledad / Desgano',
      iconEmoji: '🫂',
      tags: ['abrazo', 'calor', 'tristeza', 'autocompasión', 'soledad'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'sad_03',
      title: 'El Abrazo de la Mariposa (EMDR Suave)',
      levIntro: 'Acompañemos a ese dolor con un aleteo compasivo.',
      steps: [
        'Cruza las manos sobre el pecho enganchando los pulgares como alas de mariposa.',
        'Da golpecitos rítmicos y suaves en tus clavículas: izquierda... derecha... izquierda.',
        'Mantén el ritmo mientras dejas que cualquier emoción fluya sin retenerla.',
      ],
      psychologicalBasis: 'Estimulación bilateral táctil de baja frecuencia para procesar cargas afectivas densas.',
      category: 'Tristeza / Soledad / Desgano',
      iconEmoji: '🦋',
      tags: ['mariposa', 'emdr', 'llanto', 'soledad', 'alivio'],
      interactionType: HabitInteractionType.bilateralTap,
    ),
    const MicroHabit(
      id: 'sad_04',
      title: 'La Taza Caliente Imaginaria',
      levIntro: 'Vamos a calentar tus manos y tu centro con una bebida tibia.',
      steps: [
        'Junta las manos en forma de cuenco frente a tu pecho.',
        'Imagina sostener una taza humeante de té de manzanilla.',
        'Inhala el aroma suave imaginario y exhala dejando caer los hombros.',
      ],
      psychologicalBasis: 'Regulación térmica y efecto parasimpático mediante sugestión somatosensorial cálida.',
      category: 'Tristeza / Soledad / Desgano',
      iconEmoji: '🍵',
      tags: ['té', 'calor', 'imaginación', 'confort', 'pesadumbre'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'sad_08',
      title: 'Nube que Pasa (Defusión ACT)',
      levIntro: 'No eres la tristeza que sientes. Eres el cielo inmenso donde pasa la nube.',
      steps: [
        'Ponle forma y color al peso que sientes en el pecho.',
        'Visualízalo subiendo como una nube que flota en la pantalla.',
        'Desliza tu dedo para dejarla navegar por el cielo abierto.',
      ],
      psychologicalBasis: 'Defusión cognitiva de Terapia de Aceptación y Compromiso (ACT) respecto al estado de ánimo deprimido.',
      category: 'Tristeza / Soledad / Desgano',
      iconEmoji: '☁️',
      tags: ['nube', 'act', 'defusión', 'soltar', 'desgano'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'ang_01',
      title: 'Tensión y Soltura Relámpago (Jacobson)',
      levIntro: 'Ese enojo está acumulado en tus músculos. Vamos a descargarlo.',
      steps: [
        'Aprieta puños, hombros y dientes con fuerza durante 6 segundos. ¡Fuerte!',
        'Suelta todo de golpe, abriendo las manos y exhalando con fuerza por la boca.',
        'Siente el cosquilleo de la relajación. Repítelo 2 veces más.',
      ],
      psychologicalBasis: 'Relajación Muscular Progresiva (RMP) que drena el exceso de adrenalina acumulada.',
      category: 'Frustración / Enojo / Irritabilidad',
      iconEmoji: '⚡',
      tags: ['tensión', 'enojo', 'músculos', 'jacobson', 'descarga'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'ang_02',
      title: 'Sacudida Somática de Extremidades',
      levIntro: 'Los animalitos tiemblan para liberar tensión. Hagámoslo.',
      steps: [
        'Sacude manos y muñecas como si tuvieran gotas de agua.',
        'Suelta los hombros y da pequeños rebotes con los talones.',
        'Haz un suspiro audible mientras sacudes los brazos durante 30 segundos.',
      ],
      psychologicalBasis: 'Terminación del ciclo de estrés motriz (tremoring neurogénico) post-frustración.',
      category: 'Frustración / Enojo / Irritabilidad',
      iconEmoji: '🐾',
      tags: ['sacudida', 'estrés', 'movimiento', 'rabia', 'adrenalina'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'ang_03',
      title: 'Respiración de Enfriamiento (Sitali)',
      levIntro: 'Vamos a bajar la temperatura interna de esa molestia.',
      steps: [
        'Inhala aire lentamente por la boca haciendo un tubito con la lengua.',
        'Siente cómo el aire fresco acaricia tu garganta y pecho.',
        'Cierra la boca y exhala aire tibio por la nariz lentamente.',
      ],
      psychologicalBasis: 'Disminución térmica de mucosas orales que envía señal hipotérmica tranquilizante.',
      category: 'Frustración / Enojo / Irritabilidad',
      iconEmoji: '❄️',
      tags: ['enfriamiento', 'respiración', 'enojo', 'calor', 'paciencia'],
      interactionType: HabitInteractionType.breathGuided,
    ),
    const MicroHabit(
      id: 'slp_01',
      title: 'Pesadez Progresiva de Párpados',
      levIntro: 'El día ya terminó. La noche es tu espacio seguro para descansar.',
      steps: [
        'Acuéstate o recuéstate cómodamente y cierra los ojos suavemente.',
        'Enfoca la atención en tus párpados; imagínalos hechos de plomo tibio.',
        'A cada exhalación, siente que pesan el doble y no hay nada que mirar.',
      ],
      psychologicalBasis: 'Inducción de ondas cerebrales Alfa y reducción del tono simpático en nervios craneales.',
      category: 'Insomnio / Rumiación Nocturna',
      iconEmoji: '🌙',
      tags: ['dormir', 'noche', 'insomnio', 'ojos', 'descanso'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'slp_03',
      title: 'Respiración 4-7-8 Relámpago',
      levIntro: 'Ralenticemos el pulso para invitar a los sueños.',
      steps: [
        'Inhala silenciosamente por la nariz contando hasta 4.',
        'Sostén el aire con calma en los pulmones contando hasta 7.',
        'Exhala haciendo un sonido suave por la boca durante 8 segundos completos.',
      ],
      psychologicalBasis: 'Saturación de oxígeno tisular y estimulación vagal profunda inductora del sueño.',
      category: 'Insomnio / Rumiación Nocturna',
      iconEmoji: '🕯️',
      tags: ['dormir', '4-7-8', 'respiración', 'nocturno', 'pesadez'],
      interactionType: HabitInteractionType.countingBreath,
    ),
    const MicroHabit(
      id: 'slp_04',
      title: 'El Escaneo de los Dedos de los Pies',
      levIntro: 'Bajemos la energía de tu cabeza hasta el punto más lejano de tu cuerpo.',
      steps: [
        'Lleva toda tu atención a los dedos de tu pie izquierdo; siente su peso y temperatura.',
        'Pasa al pie derecho; afloja los tobillos y deja caer las piernas hacia afuera.',
        'Siente cómo la sangre y el calor se alejan de tu mente hacia tus pies.',
      ],
      psychologicalBasis: 'Redistribución atencional somatotópica distal que inhibe la hiperactividad del córtex dorsolateral.',
      category: 'Insomnio / Rumiación Nocturna',
      iconEmoji: '👣',
      tags: ['pies', 'atención', 'somatotópico', 'sueño', 'noche'],
      interactionType: HabitInteractionType.countingBreath,
    ),
    const MicroHabit(
      id: 'slp_07',
      title: 'La Estantería de Preocupaciones',
      levIntro: 'Tus tareas no se van a ir, pero esta noche no pueden dormir contigo.',
      steps: [
        'Visualiza un estante de madera cálida fuera de tu habitación.',
        'Desliza cada pensamiento pendiente hacia el estante con tu dedo.',
        'Cierra la puerta imaginaria: "Hasta mañana a las 8 am. Buenas noches".',
      ],
      psychologicalBasis: 'Técnica de externalización de TCC (Worry Postponement) para disolver el insomnio de mantenimiento.',
      category: 'Insomnio / Rumiación Nocturna',
      iconEmoji: '🚪',
      tags: ['estantería', 'preocupación', 'mañana', 'tcc', 'cerrar'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'crt_01',
      title: 'El Tacto Calmante en la Nuca',
      levIntro: 'Esa vocecita interna está asustada, no tiene razón. Cuidémosla.',
      steps: [
        'Lleva una mano a la parte posterior de tu cuello o nuca.',
        'Acaricia muy despacio hacia abajo, sintiendo la temperatura de tus yemas.',
        'Respira profundo reconociendo que haces lo mejor que puedes con la energía que tienes.',
      ],
      psychologicalBasis: 'Activación de fibras C-táctiles que atenúan la autocrítica y liberan dopamina calmante.',
      category: 'Culpa / Autocrítica / Impostor',
      iconEmoji: '🌿',
      tags: ['culpa', 'autocrítica', 'nuca', 'ternura', 'amabilidad'],
      interactionType: HabitInteractionType.holdPressure,
    ),
    const MicroHabit(
      id: 'crt_02',
      title: 'Agradecer a la Mente Crítica (ACT)',
      levIntro: 'Tu mente te critica porque intenta protegerte a su manera torpe.',
      steps: [
        'Escucha la frase hiriente que apareció en tu cabeza.',
        'Sonríe con compasión y dite: "Gracias, mente, por intentar mantenerme a salvo".',
        'Inhala profundo y déjala pasar como una nube sin poder sobre ti.',
      ],
      psychologicalBasis: 'Defusión cognitiva de Terapia de Aceptación y Compromiso (ACT) para desarmar la culpa.',
      category: 'Culpa / Autocrítica / Impostor',
      iconEmoji: '🪞',
      tags: ['mente', 'defusión', 'act', 'culpa', 'impostor'],
      interactionType: HabitInteractionType.timer,
    ),
    const MicroHabit(
      id: 'crt_03',
      title: 'La Perspectiva del Amigo Amable',
      levIntro: 'Si yo estuviera triste, ¿me hablarías así de feo? Seguro que no.',
      steps: [
        'Cierra los ojos y piensa en alguien que quieras con todo tu corazón.',
        'Imagínalo con la misma duda o error que cometiste hoy.',
        'Dite a ti mismo exactamente las palabras de perdón que él o ella merece.',
      ],
      psychologicalBasis: 'Descentramiento del sesgo negativo mediante empatía hacia terceras personas.',
      category: 'Culpa / Autocrítica / Impostor',
      iconEmoji: '💛',
      tags: ['amigo', 'perdón', 'compasión', 'autocuidado', 'amor'],
      interactionType: HabitInteractionType.timer,
    ),
    const MicroHabit(
      id: 'blk_01',
      title: 'El Micro-Paso de 10 Segundos',
      levIntro: 'No tienes que terminar la montaña hoy. Solo mueve un granito de arena.',
      steps: [
        'Elige solo UNA micro-acción ridículamente pequeña de tu tarea.',
        'Respira hondo y hazla durante 10 segundos exactos sin juzgar el resultado.',
        'Detente y celebra ese micro-avance: ya venciste la inercia del reposo.',
      ],
      psychologicalBasis: 'Reducción drástica del umbral de activación del cuerpo estriado (reducción de fricción límbica).',
      category: 'Bloqueo / Procrastinación / Parálisis TDAH',
      iconEmoji: '🧱',
      tags: ['bloqueo', 'procrastinar', 'tdah', 'acción', 'inercia'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'blk_02',
      title: 'Despertar Sensorial Térmico',
      levIntro: 'Saquemos a tu sistema nervioso de la niebla mental.',
      steps: [
        'Coloca las yemas de tus dedos en agua fría o frota las muñecas con algo fresco.',
        'Lleva ese frescor a las sienes y a los lados del cuello.',
        'Haz una inhalación vigorosa sintiendo cómo se aclara tu foco mental.',
      ],
      psychologicalBasis: 'Reflejo de inmersión mamífero moderado que reconfigura el tono autonómico.',
      category: 'Bloqueo / Procrastinación / Parálisis TDAH',
      iconEmoji: '💧',
      tags: ['agua', 'foco', 'niebla', 'despertar', 'energía'],
      interactionType: HabitInteractionType.countingBreath,
    ),
    const MicroHabit(
      id: 'blk_04',
      title: 'La Cuenta Regresiva 5-4-3-2-1',
      levIntro: 'Cuando contemos hasta 1, el cuerpo se moverá sin pedir permiso a la duda.',
      steps: [
        'Mira hacia adelante y cuenta con Lev: 5... 4... 3... 2... 1...',
        '¡Al llegar a 1, levántate de la silla o mueve la mano hacia la tarea!',
        'El secreto no es tener ganas, sino iniciar el micro-impulso físico.',
      ],
      psychologicalBasis: 'Regla del impulso motor que burla el bucle de sobreanálisis de la corteza prefrontal dorsolateral.',
      category: 'Bloqueo / Procrastinación / Parálisis TDAH',
      iconEmoji: '🚀',
      tags: ['54321', 'impulso', 'arranque', 'tdah', 'acción'],
      interactionType: HabitInteractionType.countingBreath,
    ),
    const MicroHabit(
      id: 'blk_05',
      title: 'Despejar el Espacio de 1 Metro',
      levIntro: 'El desorden visual satura tu memoria de trabajo. Hagamos espacio.',
      steps: [
        'Mira el metro cuadrado frente a ti en tu mesa o suelo.',
        'Elige solo UN objeto que no deba estar ahí y muévelo con tu mano.',
        'Desliza tu mano sobre la superficie despejada sintiendo el espacio limpio.',
      ],
      psychologicalBasis: 'Reducción de la carga cognitiva exógena en la memoria de trabajo de personas con TDAH.',
      category: 'Bloqueo / Procrastinación / Parálisis TDAH',
      iconEmoji: '🧹',
      tags: ['orden', 'espacio', 'limpieza', 'tdah', 'memoria'],
      interactionType: HabitInteractionType.slideRelease,
    ),
    const MicroHabit(
      id: 'pray_01',
      title: 'Oración de Entrega y Calma (Filipenses 4:6-7)',
      levIntro: 'Cierra tus ojos. Pongamos juntos todo lo que te preocupa en las manos de Dios.',
      steps: [
        'Cierra los ojos suavemente y respira hondo sintiendo el latido de tu pecho.',
        'Nombra en silencio aquello que te inquieta y dile a Dios: "Te lo entrego hoy, Señor".',
        'Medita en la promesa: "Por nada estéis afanosos... y la paz de Dios guardará vuestros corazones". (Filipenses 4:6-7)',
      ],
      psychologicalBasis: 'Regulación emocional espiritual mediante desahogo y transferencia de control al Creador.',
      category: 'Oración / Meditación Bíblica / Fe',
      iconEmoji: '🕊️',
      tags: ['oración', 'paz', 'filipenses', 'entrega', 'ansiedad', 'fe', 'dios'],
      interactionType: HabitInteractionType.timer,
    ),
    const MicroHabit(
      id: 'pray_02',
      title: 'Meditación en el Buen Pastor (Salmo 23:1-3)',
      levIntro: 'Inhala la certeza de que nada te faltará. El Señor cuida de cada detalle de tu vida.',
      steps: [
        'Inhala despacio repitiendo en tu mente: "El Señor es mi pastor, nada me faltará". (Salmos 23:1)',
        'Exhala despacio soltando la necesidad de apresurarte: "En lugares de delicados pastos me hará descansar". (Salmos 23:2)',
        'Permite que Su presencia serene tu mente: "Confortará mi alma; me guiará por sendas de justicia". (Salmos 23:3)',
      ],
      psychologicalBasis: 'Anclaje en apego seguro espiritual y reducción de la rumiación existencial mediante Salmos.',
      category: 'Oración / Meditación Bíblica / Fe',
      iconEmoji: '🌿',
      tags: ['salmo23', 'pastor', 'descanso', 'serenidad', 'fe', 'confianza'],
      interactionType: HabitInteractionType.breathGuided,
    ),
    const MicroHabit(
      id: 'pray_04',
      title: 'Fortaleza y Valentía (Josué 1:9 / Isaías 41:10)',
      levIntro: 'Si sientes miedo o incertidumbre, aférrate a esta promesa de Su fidelidad.',
      steps: [
        'Repite con convicción: "Mira que te mando que te esfuerces y seas valiente; no temas ni desmayes, porque el Señor tu Dios estará contigo". (Josué 1:9)',
        'Inhala fortaleza de Dios; exhala la sensación de desamparo.',
        'Siente la promesa: "No temas, porque yo estoy contigo; no desmayes, porque yo soy tu Dios que te esfuerzo; siempre te ayudaré". (Isaías 41:10)',
      ],
      psychologicalBasis: 'Reestructuración cognitiva basada en fe activa contra la indefensión aprendida.',
      category: 'Oración / Meditación Bíblica / Fe',
      iconEmoji: '🛡️',
      tags: ['josué', 'valentía', 'fuerza', 'fe', 'ánimo', 'confianza', 'dios'],
      interactionType: HabitInteractionType.postureRelease,
    ),
    const MicroHabit(
      id: 'pray_05',
      title: 'Plegaria de Gratitud y Alabanza (Salmo 103:1-4)',
      levIntro: 'Agradecer abre los ojos del corazón. Demos gracias por las bendiciones de hoy.',
      steps: [
        'Di en silencio: "Bendice, alma mía, al Señor, y no olvides ninguno de sus beneficios". (Salmos 103:2)',
        'Trae a tu memoria 3 bendiciones concretas de hoy (el aire que respiras, un abrazo, una provisión).',
        'Sonríe suavemente agradeciendo a Dios por Su amor incondicional y Su fidelidad.',
      ],
      psychologicalBasis: 'Inducción de afecto positivo y liberación de dopamina/serotonina mediante gratitud teocéntrica.',
      category: 'Oración / Meditación Bíblica / Fe',
      iconEmoji: '✨',
      tags: ['gratitud', 'alabanza', 'salmo103', 'gozo', 'bendición', 'agradecer'],
      interactionType: HabitInteractionType.timer,
    ),
    const MicroHabit(
      id: 'pray_06',
      title: 'Paz Nocturna de Entrega (Salmo 4:8)',
      levIntro: 'Apaga el ruido del día. Dios cuida de ti mientras duermes.',
      steps: [
        'Deja el teléfono a un lado y cierra los ojos.',
        'Pronuncia en tu mente: "En paz me acostaré, y asimismo dormiré; porque solo tú, Señor, me haces vivir confiado". (Salmos 4:8)',
        'Visualiza que el Señor guarda tu descanso y Su paz cubre tu hogar esta noche.',
      ],
      psychologicalBasis: 'Inducción del sueño mediante desactivación del sistema simpático anclado en confianza espiritual.',
      category: 'Oración / Meditación Bíblica / Fe',
      iconEmoji: '🌙',
      tags: ['dormir', 'noche', 'salmo4', 'paz', 'insomnio', 'oración'],
      interactionType: HabitInteractionType.audioGrounding,
    ),
  ];

  static MicroHabit? getById(String id) {
    try {
      return allHabits.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<MicroHabit> getByCategory(String category) {
    return allHabits.where((h) => h.category == category).toList();
  }

  static MicroHabit getRandomHabit() {
    final rand = Random();
    return allHabits[rand.nextInt(allHabits.length)];
  }

  static List<MicroHabit> searchHabits(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return allHabits;

    return allHabits.where((habit) {
      final titleMatch = habit.title.toLowerCase().contains(q);
      final introMatch = habit.levIntro.toLowerCase().contains(q);
      final basisMatch = habit.psychologicalBasis.toLowerCase().contains(q);
      final categoryMatch = habit.category.toLowerCase().contains(q);
      final tagsMatch = habit.tags.any((tag) => tag.toLowerCase().contains(q));
      return titleMatch || introMatch || basisMatch || categoryMatch || tagsMatch;
    }).toList();
  }

  static MicroHabit getRecommendedForMood(String moodTag) {
    final m = moodTag.toLowerCase();
    if (m.contains('orar') || m.contains('oracion') || m.contains('oración') || m.contains('dios') || m.contains('fe') || m.contains('versiculo') || m.contains('versículo') || m.contains('biblia')) {
      return getById('pray_01') ?? allHabits.first;
    }
    if (m.contains('tiktok') || m.contains('scroll') || m.contains('redes') || m.contains('pantalla')) {
      return getById('doom_01') ?? allHabits.first;
    }
    if (m.contains('abrumado') || m.contains('ansiedad') || m.contains('pánico') || m.contains('angustia')) {
      return getById('anx_01') ?? allHabits.first;
    }
    if (m.contains('triste') || m.contains('soledad') || m.contains('desgano') || m.contains('llorar')) {
      return getById('sad_01') ?? allHabits.first;
    }
    if (m.contains('enojo') || m.contains('rabia') || m.contains('frustra') || m.contains('ira')) {
      return getById('ang_01') ?? allHabits.first;
    }
    if (m.contains('dormir') || m.contains('insomnio') || m.contains('noche') || m.contains('desvelo')) {
      return getById('slp_01') ?? allHabits.first;
    }
    if (m.contains('culpa') || m.contains('impostor') || m.contains('error') || m.contains('crítica')) {
      return getById('crt_01') ?? allHabits.first;
    }
    if (m.contains('bloqueo') || m.contains('procrastin') || m.contains('parálisis') || m.contains('empezar')) {
      return getById('blk_01') ?? allHabits.first;
    }
    return getRandomHabit();
  }
}
