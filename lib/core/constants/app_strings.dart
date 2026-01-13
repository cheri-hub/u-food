// lib/core/constants/app_strings.dart

/// Strings do aplicativo uFood
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'uFood';
  static const String appSlogan = 'Alimente o sujeito, não o sintoma.';

  // Navegação
  static const String timeline = 'Timeline';
  static const String analytics = 'Espelho';
  static const String settings = 'Configurações';

  // Registro Alimentar
  static const String foodRecord = 'Registro Alimentar';
  static const String foodDescription = 'O que você comeu?';
  static const String foodDescriptionHint = 'Ex: Duas fatias de pizza fria...';
  static const String addPhoto = 'Adicionar foto';
  static const String whereQuestion = 'Onde?';
  static const String withWhomQuestion = 'Com quem?';
  static const String tasteQuestion = 'Sabor';
  static const String satietyQuestion = 'Saciedade';

  // Contexto - Onde
  static const String locationHome = 'Casa';
  static const String locationWork = 'Trabalho';
  static const String locationStreet = 'Rua';
  static const String locationBed = 'Cama';
  static const String locationTV = 'Frente à TV';

  // Contexto - Com quem
  static const String companyAlone = 'Sozinho';
  static const String companyFamily = 'Família';
  static const String companyCoworkers = 'Colegas';
  static const String companyDate = 'Date';

  // Sabor
  static const String tasteTasty = 'Gostoso';
  static const String tasteNeutral = 'Neutro';
  static const String tasteBad = 'Ruim';
  static const String tasteNotFelt = 'Não senti';

  // Saciedade
  static const String satietyLight = 'Leve';
  static const String satietySatisfied = 'Satisfeito';
  static const String satietyStuffed = 'Estufado';

  // Registro Emocional
  static const String feelingRecord = 'Registro Emocional';
  static const String feelingQuestion = 'Como você está se sentindo?';
  static const String recordVoice = 'Gravar áudio';
  static const String stopRecording = 'Parar gravação';
  static const String hungerTypeQuestion = 'Triagem da Fome';

  // Tipos de Fome
  static const String hungerBody = 'Fome do Corpo';
  static const String hungerBodyDesc = 'Necessidade biológica';
  static const String hungerHeart = 'Fome do Coração';
  static const String hungerHeartDesc = 'Demanda de afeto/conforto';
  static const String hungerCompulsion = 'Compulsão';
  static const String hungerCompulsionDesc = 'Urgência do Id';

  // SOS
  static const String sosButton = 'SOS';
  static const String sosTitle = 'Momento de Reflexão';

  // Frases reflexivas (Significantes Mestres)
  static const List<String> sosReflections = [
    'O que você quer calar com essa comida?',
    'Isso é fome ou ansiedade?',
    'A quem essa fome se dirige?',
    'O que aconteceu antes desse impulso?',
    'Você está tentando preencher algo?',
    'A comida vai resolver o que você sente?',
    'Respire. O impulso passa.',
    'O que você realmente precisa agora?',
    'Essa fome veio de onde?',
    'Você pode esperar mais um pouco.',
  ];

  // Analytics
  static const String wordCloud = 'Nuvem de Significantes';
  static const String moodCalendar = 'Calendário de Humor';

  // Emoções
  static const String emotionAnxiety = 'Ansiedade';
  static const String emotionSadness = 'Tristeza';
  static const String emotionAnger = 'Raiva';
  static const String emotionJoy = 'Alegria';
  static const String emotionBoredom = 'Tédio';
  static const String emotionNeutral = 'Neutro';
  static const String emotionGuilt = 'Culpa';
  static const String emotionStress = 'Estresse';

  // Ações
  static const String save = 'Salvar';
  static const String cancel = 'Cancelar';
  static const String edit = 'Editar';
  static const String delete = 'Excluir';

  // Feedback
  static const String savedSuccessfully = 'Registro salvo!';
  static const String deletedSuccessfully = 'Registro excluído!';
}
