import 'package:flutter/foundation.dart';
import 'package:vamos_app/theme/support_request_gradients.dart';

enum HelpRequestStatus { pending, helping, history }

/// Lightweight UI demo entity for Circle support requests.
class HelpRequest {
  final String id;
  final String title;

  /// Stable person reference for Dobro / Circle (UI only).
  final String personId;

  /// Relationship label shown on Home, e.g. "Tata".
  final String forPerson;

  /// Full display name when known, e.g. "Jan Kowalski".
  final String displayName;

  final String? helperName;
  final String animal;
  final String groupLabel;
  final String? circlePresetKind;
  final List<String> subtasks;
  final DateTime? dueDate;
  HelpRequestStatus status;

  /// Palette index assigned once; inherited by the accepted task.
  final int gradientIndex;

  HelpRequest({
    required this.id,
    required this.title,
    required this.personId,
    required this.forPerson,
    this.displayName = '',
    this.helperName,
    this.animal = 'rabbit',
    this.groupLabel = 'Rodzina',
    this.dueDate,
    this.circlePresetKind,
    this.subtasks = const <String>[],
    required this.status,
    int? gradientIndex,
  }) : gradientIndex = gradientIndex ??
            SupportRequestGradients.indexForId(personId);
}

/// App-wide demo store for Pomoc / support requests (UI only).
class HelpRequestStore extends ChangeNotifier {
  HelpRequestStore._() {
    _requests.addAll(<HelpRequest>[
      HelpRequest(
        id: 'pending_1',
        title: 'Zakupy spożywcze',
        personId: 'person_tata',
        forPerson: 'Tata',
        displayName: 'Jan Kowalski',
        animal: 'rabbit',
        groupLabel: 'Rodzina',
        dueDate: DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day,
          17,
        ),
        circlePresetKind: 'groceries',
        status: HelpRequestStatus.pending,
      ),
      HelpRequest(
        id: 'pending_2',
        title: 'Odbierz leki',
        personId: 'person_babcia',
        forPerson: 'Babcia Zosia',
        displayName: 'Zofia Nowak',
        animal: 'fox',
        groupLabel: 'Rodzina',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        status: HelpRequestStatus.pending,
      ),
      HelpRequest(
        id: 'pending_3',
        title: 'Transport',
        personId: 'person_ania',
        forPerson: 'Ania',
        displayName: 'Anna Wiśniewska',
        animal: 'owl',
        groupLabel: 'Przyjaciele',
        dueDate: DateTime.now().add(const Duration(days: 2)),
        status: HelpRequestStatus.pending,
      ),
      HelpRequest(
        id: 'helping_1',
        title: 'Spacer',
        personId: 'person_tata',
        forPerson: 'Tata',
        displayName: 'Jan Kowalski',
        helperName: 'Anna',
        animal: 'rabbit',
        groupLabel: 'Rodzina',
        status: HelpRequestStatus.helping,
      ),
      HelpRequest(
        id: 'history_1',
        title: 'Przygotuj posiłek',
        personId: 'person_maria',
        forPerson: 'Maria',
        displayName: 'Maria Kowalska',
        helperName: 'Jan',
        animal: 'cat',
        groupLabel: 'Rodzina',
        status: HelpRequestStatus.history,
      ),
      HelpRequest(
        id: 'history_2',
        title: 'Wyprowadź psa',
        personId: 'person_piotr',
        forPerson: 'Piotr',
        displayName: 'Piotr Zieliński',
        helperName: 'Ania',
        animal: 'turtle',
        groupLabel: 'Przyjaciele',
        status: HelpRequestStatus.history,
      ),
    ]);
  }

  static final HelpRequestStore shared = HelpRequestStore._();

  final List<HelpRequest> _requests = <HelpRequest>[];

  List<HelpRequest> get pending => _requests
      .where((HelpRequest r) => r.status == HelpRequestStatus.pending)
      .toList(growable: false);

  List<HelpRequest> get helping => _requests
      .where((HelpRequest r) => r.status == HelpRequestStatus.helping)
      .toList(growable: false);

  List<HelpRequest> get history => _requests
      .where((HelpRequest r) => r.status == HelpRequestStatus.history)
      .toList(growable: false);

  int get activeRequestCount => pending.length;

  /// Adds a newly sent support request to Pomoc (UI-only).
  void addPending(HelpRequest request) {
    _requests.insert(
      0,
      HelpRequest(
        id: request.id,
        title: request.title,
        personId: request.personId,
        forPerson: request.forPerson,
        displayName: request.displayName,
        helperName: request.helperName,
        animal: request.animal,
        groupLabel: request.groupLabel,
        dueDate: request.dueDate,
        circlePresetKind: request.circlePresetKind,
        subtasks: List<String>.from(request.subtasks),
        status: HelpRequestStatus.pending,
        gradientIndex: request.gradientIndex,
      ),
    );
    notifyListeners();
  }

  /// Accepts a pending request (moves to Pomagam). UI-only.
  void accept(String id, {String helperName = 'Ty'}) {
    final int index = _requests.indexWhere((HelpRequest r) => r.id == id);
    if (index < 0) {
      return;
    }
    final HelpRequest current = _requests[index];
    if (current.status != HelpRequestStatus.pending) {
      return;
    }
    _requests[index] = HelpRequest(
      id: current.id,
      title: current.title,
      personId: current.personId,
      forPerson: current.forPerson,
      displayName: current.displayName,
      helperName: helperName,
      animal: current.animal,
      groupLabel: current.groupLabel,
      dueDate: current.dueDate,
      circlePresetKind: current.circlePresetKind,
      subtasks: List<String>.from(current.subtasks),
      status: HelpRequestStatus.helping,
      gradientIndex: current.gradientIndex,
    );
    notifyListeners();
  }

  /// Completes a helping request (moves to Historia). UI-only.
  void complete(String id) {
    final int index = _requests.indexWhere((HelpRequest r) => r.id == id);
    if (index < 0) {
      return;
    }
    final HelpRequest current = _requests[index];
    if (current.status != HelpRequestStatus.helping) {
      return;
    }
    _requests[index] = HelpRequest(
      id: current.id,
      title: current.title,
      personId: current.personId,
      forPerson: current.forPerson,
      displayName: current.displayName,
      helperName: current.helperName,
      animal: current.animal,
      groupLabel: current.groupLabel,
      dueDate: current.dueDate,
      circlePresetKind: current.circlePresetKind,
      subtasks: List<String>.from(current.subtasks),
      status: HelpRequestStatus.history,
      gradientIndex: current.gradientIndex,
    );
    notifyListeners();
  }
}
