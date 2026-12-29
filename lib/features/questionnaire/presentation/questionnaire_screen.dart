
import 'package:material_ui/material_ui.dart';
import '../data/questionnaire_data.dart';

class QuestionnaireScreen extends StatefulWidget {
  final int childAge;

  const QuestionnaireScreen({
    super.key,
    required this.childAge,
  });

  @override
  State<QuestionnaireScreen> createState() =>
      _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final Map<int, String> answers = {};

  late List<QuestionnaireQuestion> questions;

  @override
  void initState() {
    super.initState();
    questions = getQuestionsForAge(widget.childAge);
    debugPrint('QUESTIONNAIRE LOADED: ${questions.length} questions');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Age ${widget.childAge} Questionnaire'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final question = questions[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.category,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${index + 1}. ${question.question}'),
                  const SizedBox(height: 12),
                  RadioGroup<String>(
                    groupValue: answers[index],
                    onChanged: (value) {
                      setState(() {
                        if (value != null) {
                          answers[index] = value;
                        }
                      });
                    },
                    child: Column(
                      children: responseOptions.map((option) {
                        return RadioListTile<String>(
                          title: Text(option),
                          value: option,
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
