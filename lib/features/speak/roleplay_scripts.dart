import 'package:flutter/foundation.dart';

/// A reply the learner can pick (or say). Every option "works" — some are
/// just more natural, flagged by [model] so the model answer can be shown.
@immutable
class ReplyOption {
  const ReplyOption(this.ml, this.en, {this.model = true});
  final String ml;
  final String en;
  final bool model;
}

@immutable
class RoleplayTurn {
  const RoleplayTurn(this.ml, this.en, this.replies);

  /// What the other person (voiced by Kili) says.
  final String ml;
  final String en;
  final List<ReplyOption> replies;
}

@immutable
class RoleplayScenario {
  const RoleplayScenario({
    required this.id,
    required this.emoji,
    required this.title,
    required this.blurb,
    required this.win,
    required this.turns,
  });

  final String id;
  final String emoji;
  final String title;
  final String blurb;

  /// The real ability celebrated at the end.
  final String win;
  final List<RoleplayTurn> turns;
}

/// Scripted conversations (data only). Phase 5 (@mozhi-speak-coach) adds
/// spoken replies + scoring on top; picking a reply always remains possible.
const roleplayScenarios = <RoleplayScenario>[
  RoleplayScenario(
    id: 'tea',
    emoji: '☕',
    title: 'At the tea shop',
    blurb: 'Order a chai and pay',
    win: 'You ordered tea in Malayalam.',
    turns: [
      RoleplayTurn('നമസ്കാരം! എന്ത് വേണം?', 'Hello! What would you like?', [
        ReplyOption('ഒരു ചായ വേണം', 'One tea, please'),
        ReplyOption('എനിക്ക് അറിയില്ല', "I don't know", model: false),
      ]),
      RoleplayTurn('ശരി. പാൽ വേണോ?', 'Okay. With milk?', [
        ReplyOption('വേണം, നന്ദി', 'Yes, thanks'),
        ReplyOption('വേണ്ട', "No, I don't want"),
      ]),
      RoleplayTurn('ഇതാ ചായ!', "Here's your tea!", [
        ReplyOption('എത്രയാ?', 'How much?'),
        ReplyOption('നന്ദി!', 'Thank you!'),
      ]),
      RoleplayTurn('പത്ത് രൂപ.', 'Ten rupees.', [ReplyOption('ശരി, നന്ദി!', 'Okay, thank you!')]),
    ],
  ),
  RoleplayScenario(
    id: 'auto',
    emoji: '🛺',
    title: 'Taking an auto',
    blurb: 'Say where to and agree a fare',
    win: 'You got an auto across town.',
    turns: [
      RoleplayTurn('എവിടെ പോകണം?', 'Where do you want to go?', [
        ReplyOption('ബസ് സ്റ്റാൻഡ്', 'Bus stand'),
        ReplyOption('റെയിൽവേ സ്റ്റേഷൻ', 'Railway station'),
      ]),
      RoleplayTurn('ശരി, കയറിക്കോ.', 'Okay, get in.', [
        ReplyOption('എത്ര ആകും?', 'How much will it be?'),
        ReplyOption('മീറ്റർ ഇടൂ', 'Please put the meter on'),
      ]),
      RoleplayTurn('നൂറ് രൂപ.', 'A hundred rupees.', [
        ReplyOption('കുറച്ച് കുറയ്ക്കാമോ?', 'Can you reduce it a little?'),
        ReplyOption('ശരി', 'Okay'),
      ]),
      RoleplayTurn('എത്തി!', "We're here!", [ReplyOption('നന്ദി, ചേട്ടാ!', 'Thanks, brother!')]),
    ],
  ),
  RoleplayScenario(
    id: 'directions',
    emoji: '🧭',
    title: 'Asking directions',
    blurb: 'Find the way to the temple',
    win: 'You asked for directions and understood them.',
    turns: [
      RoleplayTurn('എന്താ വേണ്ടത്?', 'What do you need?', [
        ReplyOption('അമ്പലം എവിടെയാണ്?', 'Where is the temple?'),
        ReplyOption('സഹായിക്കാമോ?', 'Can you help?', model: false),
      ]),
      RoleplayTurn('നേരെ പോയി, ഇടത്തോട്ട് തിരിയൂ.', 'Go straight, then turn left.', [
        ReplyOption('ദൂരമുണ്ടോ?', 'Is it far?'),
        ReplyOption('ശരി, മനസ്സിലായി', 'Okay, understood'),
      ]),
      RoleplayTurn('ഇല്ല, അടുത്താണ്.', "No, it's close.", [ReplyOption('വളരെ നന്ദി!', 'Thank you very much!')]),
    ],
  ),
];

RoleplayScenario? scenarioById(String id) => roleplayScenarios.where((s) => s.id == id).firstOrNull;
