import '../../models/interaction_spec.dart';
import '../../models/question.dart';
import '../../models/visual_element.dart';
import '../../models/visual_spec.dart';
import 'curated_visuals.dart';

final List<Question> trickyQuestionBank = _rawTrickyQuestionBank
    .map((q) => q.visual != null ? q : q.copyWith(visual: curatedVisualsById[q.id]))
    .toList(growable: false);

const List<Question> _rawTrickyQuestionBank = [
  // ======================== BEGINNER (8) ========================
  Question(
    id: 'tricky_001',
    category: PuzzleCategory.trickyQuestions,
    prompt: 'Which month of the year has 28 days?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'All twelve months',
    acceptedAnswers: [
      'all',
      'all 12',
      'all twelve',
      'all of them',
      'every month',
      'all months',
      'all twelve months',
      'all 12 months',
      'every single month',
      '12',
      'twelve',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Do not think only about the shortest month.',
    hint2: 'Ask yourself whether having 30 or 31 days excludes having 28 days.',
    explanation:
        'Every month has at least 28 days — February just happens to stop there in non-leap years.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_002',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A plane crashes right on the border between two countries. Where do they bury the survivors?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'They do not bury survivors',
    acceptedAnswers: [
      'nowhere',
      'nowhere they are alive',
      'you do not bury survivors',
      'they do not bury survivors',
      'do not bury survivors',
      'dont bury survivors',
      'you dont bury survivors',
      'they dont bury them',
      'no where',
      'neither',
      'alive',
      'they are alive',
      'none',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Read the last word of the question carefully.',
    hint2: 'Survivors walked away from the crash.',
    explanation:
        'You do not bury survivors because survivors are still alive.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_003',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How many animals of each species did Moses take onto the ark before the flood?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'None',
    acceptedAnswers: [
      '0',
      'zero',
      'none',
      'no animals',
      'none it was noah',
      'noah',
      'moses had no ark',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Check the name in the question, not just the number of animals.',
    hint2: 'Who actually built the ark in the flood story?',
    explanation:
        'Moses did not take any animals onto an ark — it was Noah who built the ark.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_004',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Which weighs more: one kilogram of iron or one kilogram of feathers?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'They weigh the same',
    acceptedAnswers: [
      'same',
      'equal',
      'neither',
      'both',
      'they weigh the same',
      'both weigh the same',
      'the same',
      'equal weight',
      'same weight',
      'both are 1 kg',
      'neither they weigh the same',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Focus on the measurement stated before each material.',
    hint2: 'One kilogram is still one kilogram regardless of density.',
    explanation:
        'Both weigh exactly one kilogram. Iron is denser, not heavier per kilogram.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_005',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If you overtake the runner in second place during a race, what place are you in now?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'Second place',
    acceptedAnswers: [
      '2',
      '2nd',
      'second',
      'second place',
      '2nd place',
      'two',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Think about who was ahead of second place.',
    hint2: 'You passed the person in second, not the person in first.',
    explanation:
        'By passing the runner who held second place, you take over second place while the leader stays in first.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_006',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Before Mount Everest was discovered, what was the tallest mountain on Earth?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'Mount Everest',
    acceptedAnswers: [
      'mount everest',
      'mt everest',
      'everest',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Discovering a mountain does not create it.',
    hint2: 'The mountain existed long before surveyors measured it.',
    explanation:
        'Mount Everest was still the tallest mountain on Earth — people simply had not measured or named it yet.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_007',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A farmer has 17 sheep. All but 9 run away. How many sheep does the farmer have left?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: '9',
    acceptedAnswers: ['9', 'nine'],
    inputType: AnswerInputType.numeric,
    hint1: 'Do not subtract 9 from 17 automatically.',
    hint2: 'Read the phrase "all but 9" literally.',
    explanation:
        '"All but 9 run away" means 8 ran away and 9 stayed behind, so 9 sheep remain.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_008',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'You enter a dark cabin with one match. Inside are an oil lamp, a candle, and a wood stove. Which do you light first?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'The match',
    acceptedAnswers: [
      'match',
      'the match',
      'your match',
      'one match',
      'matchstick',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Look at every flammable item mentioned, including what you brought in.',
    hint2: 'None of the three room items can ignite on their own.',
    explanation:
        'Before lighting the lamp, candle, or stove, you must light the match first.',
    source: QuestionSource.curated,
  ),

  // ======================== EASY (8) ========================
  Question(
    id: 'tricky_009',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If there are 6 apples on a table and you take away 4, how many apples do you have?',
    difficulty: DifficultyStage.easy,
    correctAnswer: '4',
    acceptedAnswers: ['4', 'four', '4 apples', 'four apples'],
    inputType: AnswerInputType.numeric,
    hint1: 'This is not asking how many remain on the table.',
    hint2: 'Count the apples in your own hands.',
    explanation:
        'You took 4 apples away, so you have 4 apples. Only 2 remain on the table.',
    source: QuestionSource.curated,
    visual: VisualSpec(
      type: VisualType.objectArrangement,
      sceneKey: 'apples_on_table',
      expectedCount: 6,
      aspectRatio: 2.0,
      caption: '6 apples on the table',
    ),
  ),
  Question(
    id: 'tricky_010',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A doctor prescribes 3 pills and tells you to take one every half hour. How many minutes will the pills last from the first pill to the last?',
    difficulty: DifficultyStage.easy,
    correctAnswer: '60',
    acceptedAnswers: ['60', 'sixty', '60 minutes', '1 hour', 'one hour'],
    inputType: AnswerInputType.numeric,
    hint1: 'You take the very first pill immediately at minute 0.',
    hint2: 'Count the intervals between 3 pills, not the pills themselves.',
    explanation:
        'Pill 1 is at 0 minutes, Pill 2 at 30 minutes, and Pill 3 at 60 minutes — a span of 60 minutes.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_011',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If you overtake the runner in last place during a race, what place are you in?',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'It is impossible',
    acceptedAnswers: [
      'impossible',
      'you cant',
      'you cannot',
      'not possible',
      'cant overtake last',
      'cannot overtake last',
      'cant',
      'cannot',
      'no one is behind last',
      'none',
      'it is impossible',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Think about where you would have to be before passing the last runner.',
    hint2: 'Nobody is behind the runner in last place.',
    explanation:
        'You cannot overtake the person in last place because there is no runner behind last place.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_012',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Some months have 30 days and some have 31 days. How many months have 28 days?',
    difficulty: DifficultyStage.easy,
    correctAnswer: '12',
    acceptedAnswers: [
      '12',
      'twelve',
      'all',
      'all 12',
      'all twelve',
      'every month',
      'all months',
    ],
    inputType: AnswerInputType.numeric,
    hint1: 'Do not confuse "exactly 28" with "at least 28".',
    hint2: 'Every single month reaches day 28 before reaching 30 or 31.',
    explanation:
        'All 12 months have 28 days. Thirty-day and thirty-one-day months include a 28th day too.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_013',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A rooster lays an egg at the exact peak of a sloped roof. Which side does the egg roll down?',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'Neither — roosters do not lay eggs',
    acceptedAnswers: [
      'neither',
      'none',
      'nowhere',
      'roosters dont lay eggs',
      'roosters do not lay eggs',
      'it doesnt',
      'does not happen',
      'no egg',
      'neither side',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Ignore the roof angle for a moment.',
    hint2: 'Check which bird is laying the egg.',
    explanation:
        'Roosters are male chickens and do not lay eggs, so there is no egg to roll.',
    source: QuestionSource.curated,
    visual: VisualSpec(
      type: VisualType.sceneIllustration,
      sceneKey: 'rooster_roof',
      aspectRatio: 2.1,
    ),
  ),
  Question(
    id: 'tricky_014',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How many birthdays does the average person actually have in a lifetime?',
    difficulty: DifficultyStage.easy,
    correctAnswer: '1',
    acceptedAnswers: [
      '1',
      'one',
      'just one',
      'only one',
      'one birthday',
      '1 birthday',
    ],
    inputType: AnswerInputType.numeric,
    hint1: 'Distinguish between a birth day and an anniversary.',
    hint2: 'You are only born on one day.',
    explanation:
        'Every person has only 1 literal birthday — the day they were born. Subsequent years are anniversaries of that day.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_015',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A clerk at a butcher shop is 180 cm tall and wears size 10 shoes. What does he weigh?',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'Meat',
    acceptedAnswers: ['meat', 'food', 'steaks', 'cutlets', 'poultry', 'beef'],
    inputType: AnswerInputType.text,
    hint1: 'The height and shoe size are distractions.',
    hint2: 'Read "What does he weigh?" as an action performed at work.',
    explanation:
        'He works at a butcher shop, so what he weighs on the scale is meat.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_016',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Mary’s father has five daughters: Nana, Nene, Nini, Nono, and who is the fifth daughter?',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'Mary',
    acceptedAnswers: ['mary'],
    inputType: AnswerInputType.text,
    hint1: 'Do not automatically follow the vowel pattern.',
    hint2: 'Reread the very first two words of the question.',
    explanation:
        'The pattern tempts you to say "Nunu", but the question states they are Mary’s father’s daughters — so the fifth is Mary.',
    source: QuestionSource.curated,
  ),

  // ======================== MEDIUM (8) ========================
  Question(
    id: 'tricky_017',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'An electric train is traveling south at 90 km/h while the wind blows east at 30 km/h. Which direction does the smoke blow?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'There is no smoke',
    acceptedAnswers: [
      'no smoke',
      'there is no smoke',
      'nowhere',
      'none',
      'neither',
      'electric trains have no smoke',
      'it has no smoke',
      'does not produce smoke',
      'zero smoke',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Speed and wind direction do not matter if nothing is emitted.',
    hint2: 'Look at what powers the train.',
    explanation:
        'An electric train does not burn coal or diesel, so it produces no smoke at all.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_018',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How much dirt is inside a rectangular hole measuring 3 meters long, 2 meters wide, and 2 meters deep?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'None',
    acceptedAnswers: [
      '0',
      'zero',
      'none',
      'nothing',
      'no dirt',
      'empty',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Do not multiply 3 × 2 × 2.',
    hint2: 'What makes a hole a hole?',
    explanation:
        'There is no dirt in a hole — if there were dirt in it, it would not be a hole.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_019',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If it takes 8 workers 10 hours to build a brick wall, how long would it take 4 workers to build that exact same already-built wall?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'Zero hours — it is already built',
    acceptedAnswers: [
      '0',
      'zero',
      'none',
      '0 hours',
      'zero hours',
      'no time',
      'already built',
      'it is already built',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Read the final words of the question closely.',
    hint2: 'Notice the phrase "already-built wall".',
    explanation:
        'The wall is already built, so 4 workers need 0 hours to build it again.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_020',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'In a one-story pink house, there is a pink couch, pink walls, pink carpets, and pink curtains. What color are the stairs?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'There are no stairs',
    acceptedAnswers: [
      'none',
      'no stairs',
      'there are no stairs',
      'does not have stairs',
      'dont have stairs',
      'no color',
      'nothing',
    ],
    inputType: AnswerInputType.text,
    hint1: 'The color pink is just there to set a pattern.',
    hint2: 'Check how many stories the house has.',
    explanation:
        'A one-story house has only one floor, so there are no stairs.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_021',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A man leaves home, turns left three times, and arrives back home to find two masked men waiting. Who are the two masked men?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'The catcher and the umpire',
    acceptedAnswers: [
      'catcher and umpire',
      'the catcher and the umpire',
      'umpire and catcher',
      'baseball players',
      'baseball',
      'catcher',
      'umpire',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Think of a diamond-shaped field, not a house.',
    hint2: '"Home" is home plate in a sport.',
    explanation:
        'He is playing baseball: running from home plate around first, second, and third bases (three left turns) brings him back to the catcher and umpire.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_022',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How many times can you subtract the number 5 from 25?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'Once',
    acceptedAnswers: [
      '1',
      'one',
      'once',
      'one time',
      'only once',
      '1 time',
    ],
    inputType: AnswerInputType.text,
    hint1: 'What happens to the number 25 after the very first subtraction?',
    hint2: 'Next time, you would be subtracting from 20, not 25.',
    explanation:
        'You can subtract 5 from 25 only once; after that, the number becomes 20.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_023',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Which letter is next in this sequence: J, F, M, A, M, J, J, ?',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'A',
    acceptedAnswers: ['a', 'august'],
    inputType: AnswerInputType.text,
    hint1: 'These letters do not follow an alphabetical offset rule.',
    hint2: 'Think of a 12-item calendar cycle starting with January.',
    explanation:
        'They are the first letters of the months of the year: January through July, followed by A for August.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_024',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Divide 30 by half and add 10. What is the result?',
    difficulty: DifficultyStage.medium,
    correctAnswer: '70',
    acceptedAnswers: ['70', 'seventy'],
    inputType: AnswerInputType.numeric,
    hint1: 'Read "divide 30 by half", not "divide 30 in half".',
    hint2: 'Dividing by 0.5 is the same as multiplying by 2.',
    explanation:
        '30 divided by 1/2 (0.5) equals 60, and 60 + 10 equals 70.',
    source: QuestionSource.curated,
  ),

  // ======================== HARD (8) ========================
  Question(
    id: 'tricky_025',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A woman shoots her husband, holds him underwater for five minutes, and then hangs him. Ten minutes later, they go out for dinner together. How?',
    difficulty: DifficultyStage.hard,
    correctAnswer: 'She is a photographer',
    acceptedAnswers: [
      'photographer',
      'she is a photographer',
      'took a photo',
      'took a picture',
      'developing a photo',
      'developed a photograph',
      'camera',
      'photo',
      'photograph',
      'picture',
      'darkroom',
    ],
    inputType: AnswerInputType.text,
    hint1: 'All three verbs have harmless everyday meanings outside crime.',
    hint2: 'Think of film photography before digital cameras.',
    explanation:
        'She took his photograph ("shot" him), submerged the print in darkroom developer fluid, and hung it up to dry.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_026',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How many individual socks must you pull out of a dark drawer containing 10 black socks and 10 white socks to be certain of having a matching pair?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '3 socks',
    acceptedAnswers: [
      '3',
      'three',
      '3 socks',
      'three socks',
      '1.5 pairs',
    ],
    inputType: AnswerInputType.numeric,
    hint1: 'Notice the word "socks" vs "pairs" — think in individual socks.',
    hint2: 'With only two colors, what happens on the third single sock you grab?',
    explanation:
        'You need 3 individual socks. Even if the first two are one black and one white, the third sock must match one of them.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_027',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If 5 machines take 5 minutes to make 5 widgets, how many minutes would 100 machines take to make 100 widgets?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '5',
    acceptedAnswers: ['5', 'five', '5 minutes', 'five minutes'],
    inputType: AnswerInputType.numeric,
    hint1: 'Find how long ONE machine takes to make ONE widget.',
    hint2: 'All 100 machines work at the same time in parallel.',
    explanation:
        'Each machine makes 1 widget in 5 minutes. Working simultaneously, 100 machines make 100 widgets in the same 5 minutes.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_028',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Two mothers and two daughters sit down to eat eggs for breakfast. They eat three eggs in total, and each person eats one whole egg. How?',
    difficulty: DifficultyStage.hard,
    correctAnswer: 'There are only three people: grandmother, mother, and daughter',
    acceptedAnswers: [
      'grandmother mother daughter',
      'three people',
      'only 3 people',
      '3 people',
      'grandmother',
      'three generations',
      'the mother is also a daughter',
      'one is both mother and daughter',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Count individuals, not roles.',
    hint2: 'One woman can hold two family relationships at the same time.',
    explanation:
        'There are three people: a grandmother, her daughter (who is also a mother), and her granddaughter — two mothers and two daughters.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_029',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Which number has the exact same number of letters in its English spelling as its numerical value?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '4',
    acceptedAnswers: ['4', 'four'],
    inputType: AnswerInputType.numeric,
    hint1: 'Check small integers by counting the letters in their names.',
    hint2: 'O-N-E has 3 letters, T-W-O has 3 letters...',
    explanation:
        'FOUR is spelled with 4 letters — the only integer in English whose letter count equals its value.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_030',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A clock reads 3:15. What is the angle in degrees between the hour hand and the minute hand?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '7.5',
    acceptedAnswers: ['7.5', '7.5 degrees', '7 1/2', '7½'],
    inputType: AnswerInputType.numeric,
    hint1: 'The hour hand does not stay frozen at 3 when the minute hand moves.',
    hint2: 'In 15 minutes (a quarter hour), the hour hand moves 1/4 of 30 degrees.',
    explanation:
        'At 3:15, the minute hand is at 90°, while the hour hand has moved a quarter of the way from 3 to 4 (97.5°). The angle is 7.5°.',
    source: QuestionSource.curated,
    visual: VisualSpec(
      type: VisualType.objectArrangement,
      aspectRatio: 2.3,
      elements: [
        VisualElement(
          id: 'clock_315',
          kind: VisualElementKind.clock,
          clockHour: 3,
          clockMinute: 15,
          label: '3:15',
        ),
      ],
    ),
  ),
  Question(
    id: 'tricky_031',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If a lily pad doubles in size every day and covers an entire pond on day 48, on which day did it cover half the pond?',
    difficulty: DifficultyStage.hard,
    correctAnswer: '47',
    acceptedAnswers: ['47', 'day 47', 'forty seven', 'forty-seven'],
    inputType: AnswerInputType.numeric,
    hint1: 'Do not divide 48 by 2.',
    hint2: 'Work backward one day from full coverage.',
    explanation:
        'Since the lily pad doubles every day, it had to cover half the pond on day 47 in order to fill the whole pond on day 48.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_032',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'What occurs once in a minute, twice in a moment, and never in a thousand years?',
    difficulty: DifficultyStage.hard,
    correctAnswer: 'The letter M',
    acceptedAnswers: ['m', 'letter m', 'the letter m'],
    inputType: AnswerInputType.text,
    hint1: 'Look at the spelling of the time periods, not their durations.',
    hint2: 'Count the occurrences of a single consonant in "minute" and "moment".',
    explanation:
        'The letter M appears once in "minute", twice in "moment", and zero times in "a thousand years".',
    source: QuestionSource.curated,
  ),

  // ======================== EXPERT (8) ========================
  Question(
    id: 'tricky_033',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A book costs 10 dollars plus half its own price. How much does the book cost in dollars?',
    difficulty: DifficultyStage.expert,
    correctAnswer: '20',
    acceptedAnswers: ['20', 'twenty', '20 dollars', '\$20'],
    inputType: AnswerInputType.numeric,
    hint1: 'The answer is not 15.',
    hint2: 'If half the price plus 10 equals the full price, what must 10 equal?',
    explanation:
        'Price = 10 + 0.5 × Price, so 0.5 × Price = 10, which means the book costs 20 dollars.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_034',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'You throw a ball as hard as you can, and without hitting anything or being attached to anything, it stops and comes right back to you. Which direction did you throw it?',
    difficulty: DifficultyStage.expert,
    correctAnswer: 'Straight up',
    acceptedAnswers: [
      'up',
      'straight up',
      'upward',
      'upwards',
      'into the air',
      'in the air',
      'vertically',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Gravity is the only force acting on the ball.',
    hint2: 'What goes up must come down.',
    explanation:
        'You threw the ball straight up into the air; gravity slowed it to a stop and pulled it right back down to you.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_035',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A snail climbs up a 10-meter well. Each day it climbs 3 meters, and each night it slips back 2 meters. On which day does it reach the top?',
    difficulty: DifficultyStage.expert,
    correctAnswer: '8',
    acceptedAnswers: ['8', 'day 8', 'eight', 'eighth', 'eighth day'],
    inputType: AnswerInputType.numeric,
    hint1: 'Once it reaches 10 meters during the day, it will not slip back at night.',
    hint2: 'Where is the snail at the end of Day 7?',
    explanation:
        'After 7 full days and nights, the snail is at 7 meters. On Day 8 it climbs 3 meters to reach 10 meters and escapes before nightfall.',
    source: QuestionSource.curated,
    visual: VisualSpec(
      type: VisualType.sceneIllustration,
      sceneKey: 'snail_well',
      aspectRatio: 1.75,
    ),
  ),
  Question(
    id: 'tricky_036',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A bat and a ball together cost \$1.10. The bat costs \$1.00 more than the ball. How many cents does the ball cost?',
    difficulty: DifficultyStage.expert,
    correctAnswer: '5',
    acceptedAnswers: ['5', 'five', '5 cents', '0.05'],
    inputType: AnswerInputType.numeric,
    hint1: 'If the ball cost 10 cents, the bat would cost \$1.10, totaling \$1.20.',
    hint2: 'Let ball = x, bat = x + 100 cents, and total = 110 cents.',
    explanation:
        'With ball = 5 cents and bat = \$1.05, the difference is \$1.00 and the total is \$1.10.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_037',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Which three consecutive whole numbers give the exact same result whether you add them together or multiply them together?',
    difficulty: DifficultyStage.expert,
    correctAnswer: '1, 2, 3',
    acceptedAnswers: [
      '1, 2, 3',
      '1 2 3',
      '1,2,3',
      '1 and 2 and 3',
      'one two three',
      '1, 2, and 3',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Keep the numbers very small.',
    hint2: 'Try checking a sum equal to 6.',
    explanation:
        '1 + 2 + 3 = 6 and 1 × 2 × 3 = 6. (Also -1, 0, 1 works in integers, while 1, 2, 3 are the positive whole numbers.)',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_038',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A person born in 1990 celebrated their 20th birthday in 1970. How is that possible?',
    difficulty: DifficultyStage.expert,
    correctAnswer: 'The dates are in BC',
    acceptedAnswers: [
      'bc',
      'bce',
      'before christ',
      'in bc',
      'dates are bc',
      'years are bc',
      '1990 bc',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Think about a timeline where year numbers decrease as time moves forward.',
    hint2: 'Before Common Era years count backward toward zero.',
    explanation:
        'In BC (BCE) years, time moves forward as the number decreases: born in 1990 BC, 20 years later is 1970 BC.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_039',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'In a knockout tennis tournament with 64 players, every match eliminates one player. How many matches are played in total to crown a single champion?',
    difficulty: DifficultyStage.expert,
    correctAnswer: '63',
    acceptedAnswers: ['63', 'sixty three', 'sixty-three'],
    inputType: AnswerInputType.numeric,
    hint1: 'You do not need to sum 32 + 16 + 8 + 4 + 2 + 1 (though that works too).',
    hint2: 'Every match removes exactly one player, and only one winner remains.',
    explanation:
        'To go from 64 players down to 1 champion, 63 players must be eliminated — requiring exactly 63 matches.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_040',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'What common English word becomes shorter when you add two letters to it?',
    difficulty: DifficultyStage.expert,
    correctAnswer: 'Short',
    acceptedAnswers: ['short', 'the word short'],
    inputType: AnswerInputType.text,
    hint1: 'Do not think about physical length.',
    hint2: 'Add the suffix "-er" to a five-letter adjective.',
    explanation:
        'Adding the two letters "er" to the word "short" literally turns it into the word "shorter".',
    source: QuestionSource.curated,
  ),

  // ======================== MASTER (8) ========================
  Question(
    id: 'tricky_041',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'You drive a car 10 km uphill at 20 km/h. How fast would you need to drive 10 km downhill to average 40 km/h for the whole 20 km trip?',
    difficulty: DifficultyStage.master,
    correctAnswer: 'It is impossible',
    acceptedAnswers: [
      'impossible',
      'not possible',
      'it is impossible',
      'cannot',
      'cant',
      'infinite',
      'infinity',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Calculate how much total time a 20 km trip at 40 km/h is allowed to take.',
    hint2: 'Check how much time you already spent driving uphill.',
    explanation:
        'Averaging 40 km/h over 20 km allows 30 minutes total. Driving 10 km at 20 km/h already used up all 30 minutes, leaving zero time for the return.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_042',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'How many times in 12 hours do the hour and minute hands of a standard analog clock overlap completely?',
    difficulty: DifficultyStage.master,
    correctAnswer: '11',
    acceptedAnswers: ['11', 'eleven', '11 times'],
    inputType: AnswerInputType.numeric,
    hint1: 'It is slightly fewer than 12.',
    hint2: 'Think about what happens between 11:00 and 1:00.',
    explanation:
        'The hands overlap once every 12/11 hours, so in 12 hours they coincide 11 times (the 11 o’clock and 12 o’clock crossings merge at 12:00).',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_043',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A blindfolded person flips a fair coin 10 times and gets 10 heads in a row. What is the percentage chance the 11th flip is heads?',
    difficulty: DifficultyStage.master,
    correctAnswer: '50',
    acceptedAnswers: ['50', '50%', 'fifty', 'fifty percent'],
    inputType: AnswerInputType.numeric,
    hint1: 'Coins have no memory of earlier tosses.',
    hint2: 'The problem explicitly specifies a fair coin.',
    explanation:
        'Each toss of a fair coin is independent, so the probability on the 11th flip remains 50%.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_044',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A book has pages numbered 1 to 100. How many times does the digit 9 appear in the page numbers?',
    difficulty: DifficultyStage.master,
    correctAnswer: '20',
    acceptedAnswers: ['20', 'twenty'],
    inputType: AnswerInputType.numeric,
    hint1: 'Count both the units place and the tens place separately.',
    hint2: 'Do not forget page 99 contains two 9s.',
    explanation:
        '9 appears 10 times in the units digit (9, 19, ..., 99) and 10 times in the tens digit (90, 91, ..., 99), giving 20 occurrences in total.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_045',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Three friends split a \$30 hotel room (\$10 each). The manager gives \$5 back to the bellhop, who keeps \$2 and returns \$1 to each friend. Now each paid \$9 (\$27 total) plus the \$2 kept equals \$29. Where did the missing dollar go?',
    difficulty: DifficultyStage.master,
    correctAnswer: 'Nowhere — the \$2 should be subtracted, not added',
    acceptedAnswers: [
      'nowhere',
      'no missing dollar',
      'there is no missing dollar',
      'math error',
      'wrong addition',
      'subtracted not added',
      '27 minus 2',
      '25 plus 2',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Trace where the \$30 actually sits: \$25 with the hotel, \$2 with the bellhop, \$3 with the guests.',
    hint2: 'The \$27 paid by the guests already includes the bellhop’s \$2.',
    explanation:
        'There is no missing dollar. The \$27 paid equals \$25 (room) + \$2 (bellhop). Adding \$2 again double-counts it instead of adding the \$3 refunded.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_046',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'If 100 people live in a room and 99% of them are right-handed, how many right-handed people must leave so that exactly 98% of the remaining people are right-handed?',
    difficulty: DifficultyStage.master,
    correctAnswer: '50',
    acceptedAnswers: ['50', 'fifty'],
    inputType: AnswerInputType.numeric,
    hint1: 'One left-handed person stays in the room the entire time.',
    hint2: 'If 1 person equals 2% of the room, how many total people are in the room?',
    explanation:
        '1 non-right-handed person must become 2% of the total, meaning 50 people remain in total — so 50 right-handed people must leave.',
    source: QuestionSource.curated,
  ),
  Question(
    id: 'tricky_047',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'A rope ladder hangs over the side of a ship with rungs 30 cm apart. The bottom rung touches the water. If the tide rises 90 cm, how many rungs will be underwater?',
    difficulty: DifficultyStage.master,
    correctAnswer: '0',
    acceptedAnswers: [
      '0',
      'zero',
      'none',
      'no rungs',
      'zero rungs',
      'none ship rises with tide',
    ],
    inputType: AnswerInputType.numeric,
    hint1: 'Remember what the ladder is attached to.',
    hint2: 'Does a floating ship stay fixed to the sea floor?',
    explanation:
        'Because the ship floats on the water, the ship and the ladder rise together with the tide — so 0 rungs go underwater.',
    source: QuestionSource.curated,
    visual: VisualSpec(
      type: VisualType.sceneIllustration,
      sceneKey: 'ship_ladder',
      aspectRatio: 2.0,
    ),
  ),
  Question(
    id: 'tricky_048',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Write down the only English number greater than zero whose letters appear in strictly alphabetical order.',
    difficulty: DifficultyStage.master,
    correctAnswer: '40',
    acceptedAnswers: ['40', 'forty'],
    inputType: AnswerInputType.text,
    hint1: 'Check multiples of ten.',
    hint2: 'Look closely at F-O-R-T-Y.',
    explanation:
        'FORTY (F, O, R, T, Y) has every letter in alphabetical order. Note it is spelled "forty", not "fourty".',
    source: QuestionSource.curated,
  ),

  // ======================== INTERACTIVE TRICKY PUZZLES (6) ========================
  Question(
    id: 'tricky_049',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Four identical glasses hold water. Which glass holds the most water?',
    difficulty: DifficultyStage.beginner,
    correctAnswer: 'Glass C',
    acceptedAnswers: ['glass c', 'c'],
    inputType: AnswerInputType.text,
    hint1: 'Look at the shaded water line inside each identical glass.',
    hint2: 'Compare the height of the liquid surface across all four glasses.',
    explanation:
        'Since all four glasses have identical dimensions, Glass C (filled to 85%) holds the greatest volume of water.',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.selectOne,
      instruction: 'Tap the glass containing the most water.',
      items: [
        InteractionItem(
          id: 'glass_a',
          label: 'Glass A',
          element: VisualElement(
            id: 'g_a',
            kind: VisualElementKind.glass,
            fillLevel: 0.28,
          ),
        ),
        InteractionItem(
          id: 'glass_b',
          label: 'Glass B',
          element: VisualElement(
            id: 'g_b',
            kind: VisualElementKind.glass,
            fillLevel: 0.55,
          ),
        ),
        InteractionItem(
          id: 'glass_c',
          label: 'Glass C',
          element: VisualElement(
            id: 'g_c',
            kind: VisualElementKind.glass,
            fillLevel: 0.85,
          ),
        ),
        InteractionItem(
          id: 'glass_d',
          label: 'Glass D',
          element: VisualElement(
            id: 'g_d',
            kind: VisualElementKind.glass,
            fillLevel: 0.42,
          ),
        ),
      ],
      correctAnswerIds: ['glass_c'],
    ),
  ),
  Question(
    id: 'tricky_050',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Four shapes are shown below. Which shape is fundamentally different from the other three?',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'Circle',
    acceptedAnswers: ['circle'],
    inputType: AnswerInputType.text,
    hint1: 'Ignore the color or size — count corners and straight edges.',
    hint2: 'Three of the shapes are polygons made of straight line segments.',
    explanation:
        'Triangle, Square, and Pentagon are all polygons with straight sides and corners; the Circle has a single curved boundary with zero corners.',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.selectOne,
      instruction: 'Tap the shape that does not belong.',
      items: [
        InteractionItem(
          id: 'shape_tri',
          label: 'Triangle',
          element: VisualElement(
            id: 'st',
            kind: VisualElementKind.triangle,
          ),
        ),
        InteractionItem(
          id: 'shape_sq',
          label: 'Square',
          element: VisualElement(
            id: 'ss',
            kind: VisualElementKind.square,
          ),
        ),
        InteractionItem(
          id: 'shape_cir',
          label: 'Circle',
          element: VisualElement(
            id: 'sc',
            kind: VisualElementKind.circle,
          ),
        ),
        InteractionItem(
          id: 'shape_pent',
          label: 'Pentagon',
          element: VisualElement(
            id: 'sp',
            kind: VisualElementKind.pentagon,
          ),
        ),
      ],
      correctAnswerIds: ['shape_cir'],
    ),
  ),
  Question(
    id: 'tricky_051',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Arrange these everyday liquid containers from SMALLEST typical capacity to LARGEST.',
    difficulty: DifficultyStage.easy,
    correctAnswer: 'Drinking Glass → Bottle → Storage Jar',
    acceptedAnswers: [
      'drinking glass bottle storage jar',
      'glass bottle jar',
    ],
    inputType: AnswerInputType.text,
    hint1: 'Start with what holds a single serving of water.',
    hint2: 'A bottle holds more than a drinking glass, and a storage jar holds the most.',
    explanation:
        'Ordered by typical capacity from smallest to largest: Drinking Glass (~250 mL) → Bottle (~750 mL) → Storage Jar (~2 L).',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.reorderSequence,
      instruction: 'Drag or use arrows to order from smallest (1) to largest (3).',
      items: [
        InteractionItem(
          id: 'item_jar',
          label: 'Large Storage Jar',
          sublabel: '~2 Liters',
          element: VisualElement(
            id: 'ij',
            kind: VisualElementKind.container,
            fillLevel: 0.7,
          ),
        ),
        InteractionItem(
          id: 'item_glass',
          label: 'Drinking Glass',
          sublabel: '~250 mL',
          element: VisualElement(
            id: 'ig',
            kind: VisualElementKind.glass,
            fillLevel: 0.7,
          ),
        ),
        InteractionItem(
          id: 'item_bottle',
          label: 'Water Bottle',
          sublabel: '~750 mL',
          element: VisualElement(
            id: 'ib',
            kind: VisualElementKind.bottle,
            fillLevel: 0.7,
          ),
        ),
      ],
      correctAnswerIds: ['item_glass', 'item_bottle', 'item_jar'],
    ),
  ),
  Question(
    id: 'tricky_052',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Look closely at the hands on these four clocks. Tap the clock whose hour and minute hands form the SMALLEST angle.',
    difficulty: DifficultyStage.medium,
    correctAnswer: '3:15',
    acceptedAnswers: ['3:15', '3 15'],
    inputType: AnswerInputType.text,
    hint1: 'At 3:00 and 9:00, the hands form a right angle (90°).',
    hint2: 'At 3:15, the minute hand is at 3 while the hour hand has only moved slightly past 3.',
    explanation:
        'At 3:15, the hands are separated by only 7.5°, compared with 90° at 3:00 and 9:00, and 180° at 6:00.',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.selectOne,
      instruction: 'Tap the clock with the smallest angle between its hands.',
      items: [
        InteractionItem(
          id: 'clk_300',
          label: '3:00',
          element: VisualElement(
            id: 'c300',
            kind: VisualElementKind.clock,
            clockHour: 3,
            clockMinute: 0,
          ),
        ),
        InteractionItem(
          id: 'clk_315',
          label: '3:15',
          element: VisualElement(
            id: 'c315',
            kind: VisualElementKind.clock,
            clockHour: 3,
            clockMinute: 15,
          ),
        ),
        InteractionItem(
          id: 'clk_600',
          label: '6:00',
          element: VisualElement(
            id: 'c600',
            kind: VisualElementKind.clock,
            clockHour: 6,
            clockMinute: 0,
          ),
        ),
        InteractionItem(
          id: 'clk_900',
          label: '9:00',
          element: VisualElement(
            id: 'c900',
            kind: VisualElementKind.clock,
            clockHour: 9,
            clockMinute: 0,
          ),
        ),
      ],
      correctAnswerIds: ['clk_315'],
    ),
  ),
  Question(
    id: 'tricky_053',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Select EVERY container below that is strictly MORE than half full.',
    difficulty: DifficultyStage.medium,
    correctAnswer: 'Bottle B and Glass D',
    acceptedAnswers: ['bottle b and glass d', 'b and d'],
    inputType: AnswerInputType.text,
    hint1: 'Check whether the liquid line sits above the vertical midpoint.',
    hint2: 'Exactly two containers are filled past 50%.',
    explanation:
        'Glass A (30%) and Jar C (45%) are below half full, whereas Bottle B (75%) and Glass D (85%) are both more than half full.',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.selectMultiple,
      instruction: 'Tap all containers that are more than 50% full.',
      items: [
        InteractionItem(
          id: 'c_a',
          label: 'Glass A',
          element: VisualElement(
            id: 'ca',
            kind: VisualElementKind.glass,
            fillLevel: 0.30,
          ),
        ),
        InteractionItem(
          id: 'c_b',
          label: 'Bottle B',
          element: VisualElement(
            id: 'cb',
            kind: VisualElementKind.bottle,
            fillLevel: 0.75,
          ),
        ),
        InteractionItem(
          id: 'c_c',
          label: 'Jar C',
          element: VisualElement(
            id: 'cc',
            kind: VisualElementKind.container,
            fillLevel: 0.45,
          ),
        ),
        InteractionItem(
          id: 'c_d',
          label: 'Glass D',
          element: VisualElement(
            id: 'cd',
            kind: VisualElementKind.glass,
            fillLevel: 0.85,
          ),
        ),
      ],
      correctAnswerIds: ['c_b', 'c_d'],
    ),
  ),
  Question(
    id: 'tricky_054',
    category: PuzzleCategory.trickyQuestions,
    prompt:
        'Place the 2 kg, 5 kg, and 8 kg boxes onto the three shelves so that: Shelf B is heavier than Shelf C, Shelf A is NOT the heaviest, and Shelf C is NOT the lightest.',
    difficulty: DifficultyStage.hard,
    correctAnswer: 'Shelf A: 2 kg, Shelf B: 8 kg, Shelf C: 5 kg',
    acceptedAnswers: ['shelf a 2 kg shelf b 8 kg shelf c 5 kg'],
    inputType: AnswerInputType.text,
    hint1: 'If Shelf B is heavier than Shelf C, can Shelf C hold the 8 kg box?',
    hint2: 'Since Shelf C is neither the heaviest (8 kg) nor the lightest (2 kg), Shelf C must hold 5 kg.',
    explanation:
        'Shelf C cannot be 8 kg (nothing is heavier) and cannot be 2 kg (not the lightest), so Shelf C = 5 kg. Since Shelf B > Shelf C, Shelf B = 8 kg, leaving Shelf A = 2 kg.',
    source: QuestionSource.curated,
    interaction: InteractionSpec(
      type: InteractionType.placeIntoTargets,
      instruction: 'Drag (or tap) each weighted box onto its valid shelf.',
      targets: [
        InteractionTarget(id: 'shelf_a', label: 'Shelf A (Not heaviest)'),
        InteractionTarget(id: 'shelf_b', label: 'Shelf B (> Shelf C)'),
        InteractionTarget(id: 'shelf_c', label: 'Shelf C (Not lightest)'),
      ],
      items: [
        InteractionItem(
          id: 'w_2',
          label: '2 kg Box',
          element: VisualElement(
            id: 'w2',
            kind: VisualElementKind.box,
            sizeScale: 0.75,
          ),
        ),
        InteractionItem(
          id: 'w_5',
          label: '5 kg Box',
          element: VisualElement(
            id: 'w5',
            kind: VisualElementKind.box,
            sizeScale: 0.9,
            colorRole: VisualColorRole.muted,
          ),
        ),
        InteractionItem(
          id: 'w_8',
          label: '8 kg Box',
          element: VisualElement(
            id: 'w8',
            kind: VisualElementKind.box,
            sizeScale: 1.08,
            colorRole: VisualColorRole.accent,
          ),
        ),
      ],
      correctAnswerIds: [
        'shelf_a:w_2',
        'shelf_b:w_8',
        'shelf_c:w_5',
      ],
    ),
  ),
];
