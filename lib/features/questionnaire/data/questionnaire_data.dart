
class QuestionnaireQuestion {
  final int age;
  final String category;
  final String question;

  const QuestionnaireQuestion({
    required this.age,
    required this.category,
    required this.question,
  });
}
const List<String> responseOptions = [
  'Yes',
  'Sometimes',
  'Not yet',
  'Not sure',
];


const List<QuestionnaireQuestion> questionnaireQuestions = [
  // Age 1 ΓÇô Language and communication
  QuestionnaireQuestion(
    age: 1,
    category: 'Language and Communication',
    question: 'Does your child respond when you call their name?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Language and Communication',
    question: 'Does your child understand simple words such as come, no or give?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Language and Communication',
    question: 'Does your child use gestures such as pointing or waving?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Language and Communication',
    question: 'Does your child try to imitate sounds made by others?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Language and Communication',
    question: 'Does your child use meaningful words to communicate?',
  ),

  // Age 1 ΓÇô Number and quantity awareness
  QuestionnaireQuestion(
    age: 1,
    category: 'Number and Quantity',
    question: 'Does your child show interest in stacking or sorting toys?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Number and Quantity',
    question: 'Does your child notice when a familiar object is missing?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Number and Quantity',
    question: 'Does your child understand simple words such as more?',
  ),

  // Age 1 ΓÇô Attention and self-regulation
  QuestionnaireQuestion(
    age: 1,
    category: 'Attention and Self-regulation',
    question: 'Does your child briefly focus on a favourite toy?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Attention and Self-regulation',
    question: 'Does your child respond when you try to get their attention?',
  ),
  QuestionnaireQuestion(
    age: 1,
    category: 'Attention and Self-regulation',
    question: 'Can your child settle down with help when upset?',
  ),

  // Age 2 ΓÇô Language and Communication
  QuestionnaireQuestion(
    age: 2,
    category: 'Language and Communication',
    question: 'Does your child use two-word combinations?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Language and Communication',
    question: 'Can your child name familiar objects or animals?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Language and Communication',
    question: 'Can your child follow simple two-step instructions?',
  ),

  // Age 2 ΓÇô Number and Quantity
  QuestionnaireQuestion(
    age: 2,
    category: 'Number and Quantity',
    question: 'Can your child identify one object when asked?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Number and Quantity',
    question: 'Can your child match similar objects in pairs?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Number and Quantity',
    question: 'Can your child group objects by colour or shape?',
  ),

  // Age 2 ΓÇô Attention and Self-regulation
  QuestionnaireQuestion(
    age: 2,
    category: 'Attention and Self-regulation',
    question: 'Can your child remain engaged in a favourite activity briefly?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Attention and Self-regulation',
    question: 'Can your child follow a simple instruction during play?',
  ),
  QuestionnaireQuestion(
    age: 2,
    category: 'Attention and Self-regulation',
    question: 'Does your child find it difficult to wait briefly for a turn?',
  ),


  // Age 3 ΓÇô Language and Communication
  QuestionnaireQuestion(
    age: 3,
    category: 'Language and Communication',
    question: 'Can your child speak in sentences of three or more words?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Language and Communication',
    question: 'Can your child describe what is happening in a picture?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Language and Communication',
    question: 'Can your child remember and repeat parts of a familiar rhyme?',
  ),

  // Age 3 ΓÇô Number and Quantity
  QuestionnaireQuestion(
    age: 3,
    category: 'Number and Quantity',
    question: 'Can your child count a few objects with assistance?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Number and Quantity',
    question: 'Can your child identify basic shapes such as circles and squares?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Number and Quantity',
    question: 'Can your child compare two groups and identify which has more?',
  ),

  // Age 3 ΓÇô Attention and Self-regulation
  QuestionnaireQuestion(
    age: 3,
    category: 'Attention and Self-regulation',
    question: 'Can your child stay engaged in a simple activity for a few minutes?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Attention and Self-regulation',
    question: 'Can your child follow simple instructions during play?',
  ),
  QuestionnaireQuestion(
    age: 3,
    category: 'Attention and Self-regulation',
    question: 'Does your child find it difficult to wait for their turn?',
  ),

  // Age 4 ΓÇô Language and Communication
  QuestionnaireQuestion(
    age: 4,
    category: 'Language and Communication',
    question: 'Can your child recognize some letters of the alphabet?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Language and Communication',
    question: 'Can your child identify the beginning sound of familiar words?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Language and Communication',
    question: 'Can your child recognize their own written name?',
  ),

  // Age 4 ΓÇô Number and Quantity
  QuestionnaireQuestion(
    age: 4,
    category: 'Number and Quantity',
    question: 'Can your child count objects up to five?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Number and Quantity',
    question: 'Can your child recognize written numbers from 1 to 5?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Number and Quantity',
    question: 'Can your child compare two groups and identify which has fewer?',
  ),

  // Age 4 ΓÇô Attention and Self-regulation
  QuestionnaireQuestion(
    age: 4,
    category: 'Attention and Self-regulation',
    question: 'Can your child stay engaged in a structured activity for a few minutes?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Attention and Self-regulation',
    question: 'Can your child follow instructions containing two steps?',
  ),
  QuestionnaireQuestion(
    age: 4,
    category: 'Attention and Self-regulation',
    question: 'Does your child frequently interrupt others during activities?',
  ),

  // Age 5 ΓÇô Language and Communication
  QuestionnaireQuestion(
    age: 5,
    category: 'Language and Communication',
    question: 'Can your child recognize most uppercase letters?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Language and Communication',
    question: 'Can your child identify the sounds associated with some letters?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Language and Communication',
    question: 'Can your child recognize and produce simple rhyming words?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Language and Communication',
    question: 'Can your child write or copy their own name?',
  ),

  // Age 5 ΓÇô Number and Quantity
  QuestionnaireQuestion(
    age: 5,
    category: 'Number and Quantity',
    question: 'Can your child count objects accurately up to ten?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Number and Quantity',
    question: 'Can your child recognize written numbers from 1 to 10?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Number and Quantity',
    question: 'Can your child match numbers with their quantities?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Number and Quantity',
    question: 'Can your child solve simple addition problems using objects?',
  ),

  // Age 5 ΓÇô Attention and Self-regulation
  QuestionnaireQuestion(
    age: 5,
    category: 'Attention and Self-regulation',
    question: 'Does your child frequently lose focus during learning activities?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Attention and Self-regulation',
    question: 'Does your child have difficulty completing tasks after understanding instructions?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Attention and Self-regulation',
    question: 'Does your child frequently forget simple instructions?',
  ),
  QuestionnaireQuestion(
    age: 5,
    category: 'Attention and Self-regulation',
    question: 'Does your child find it difficult to wait for their turn?',
  ),

];


List<QuestionnaireQuestion> getQuestionsForAge(int childAge) {
  return questionnaireQuestions
      .where((question) => question.age <= childAge)
      .toList();
}


