import 'package:flutter/material.dart';
import 'package:vamos_app/widgets/circle/circle_person_avatar.dart';

enum CircleTaskKind {
  groceries,
  pickupMeds,
  transport,
  doctorVisit,
  meal,
  walk,
  cleaning,
  walkDog,
  custom,
}

class CircleTaskFields {
  final bool customName;
  final bool shoppingList;
  final bool extraInfo;
  final String extraInfoLabel;
  final bool fromPlace;
  final bool toPlace;
  final bool place;
  final String placeLabel;
  final bool duration;
  final bool note;

  const CircleTaskFields({
    this.customName = false,
    this.shoppingList = false,
    this.extraInfo = false,
    this.extraInfoLabel = 'Dodaj informację',
    this.fromPlace = false,
    this.toPlace = false,
    this.place = false,
    this.placeLabel = 'Gdzie?',
    this.duration = false,
    this.note = true,
  });
}

/// Mutable UI draft for the Circle help-request flow.
class CircleHelpDraft {
  CircleHelpDraft({
    required this.kind,
    required this.title,
    required this.icon,
    this.suggestedPersonName,
    this.suggestedAnimal,
  });

  final CircleTaskKind kind;
  String title;
  final IconData icon;
  final String? suggestedPersonName;
  final CircleAnimalKind? suggestedAnimal;

  String customName = '';
  final List<String> subtasks = <String>[];
  String extraInfo = '';
  String fromPlace = '';
  String toPlace = '';
  String place = '';
  String? durationLabel;
  String note = '';

  DateTime? date;
  TimeOfDay? time;

  String? personName;
  CircleAnimalKind? personAnimal;
  String? personId;
  String? personDisplayName;
  String? destinationLabel;

  CircleTaskFields get fields {
    switch (kind) {
      case CircleTaskKind.groceries:
        return const CircleTaskFields(shoppingList: true);
      case CircleTaskKind.walk:
        return const CircleTaskFields(
          place: true,
          placeLabel: 'Gdzie?',
          duration: true,
        );
      case CircleTaskKind.transport:
        return const CircleTaskFields(fromPlace: true, toPlace: true);
      case CircleTaskKind.pickupMeds:
        return const CircleTaskFields(
          place: true,
          placeLabel: 'Gdzie odebrać?',
          extraInfo: true,
          extraInfoLabel: 'Nazwa / informacja o lekach',
        );
      case CircleTaskKind.doctorVisit:
        return const CircleTaskFields(
          place: true,
          placeLabel: 'Gdzie?',
          extraInfo: true,
          extraInfoLabel: 'Lekarz / placówka',
        );
      case CircleTaskKind.meal:
        return const CircleTaskFields(
          extraInfo: true,
          extraInfoLabel: 'Co przygotować?',
        );
      case CircleTaskKind.cleaning:
        return const CircleTaskFields(
          extraInfo: true,
          extraInfoLabel: 'Co zrobić?',
        );
      case CircleTaskKind.walkDog:
        return const CircleTaskFields(
          place: true,
          placeLabel: 'Gdzie?',
          duration: true,
        );
      case CircleTaskKind.custom:
        return const CircleTaskFields(
          customName: true,
          extraInfo: true,
          extraInfoLabel: 'Dodatkowe informacje',
        );
    }
  }

  String get displayTitle {
    if (kind == CircleTaskKind.custom) {
      final String name = customName.trim();
      return name.isEmpty ? 'Własne zadanie' : name;
    }
    return title;
  }

  bool get hasWhen => date != null || time != null;

  DateTime? get combinedDueDate {
    if (date == null && time == null) {
      return null;
    }
    final DateTime day = date ?? DateTime.now();
    if (time == null) {
      return DateTime(day.year, day.month, day.day);
    }
    return DateTime(day.year, day.month, day.day, time!.hour, time!.minute);
  }

  static CircleHelpDraft fromPreset({
    required CircleTaskKind kind,
    required String title,
    required IconData icon,
    String? suggestedPersonName,
    CircleAnimalKind? suggestedAnimal,
  }) {
    return CircleHelpDraft(
      kind: kind,
      title: title,
      icon: icon,
      suggestedPersonName: suggestedPersonName,
      suggestedAnimal: suggestedAnimal,
    )..personName = suggestedPersonName
      ..personAnimal = suggestedAnimal
      ..applyKnownPersonDetails();
  }

  void applyKnownPersonDetails() {
    switch (personName) {
      case 'Tata':
        personId = 'person_tata';
        personDisplayName = 'Jan Kowalski';
      case 'Babcia Zosia':
        personId = 'person_babcia';
        personDisplayName = 'Zofia Nowak';
      case 'Ania':
        personId = 'person_ania';
        personDisplayName = 'Anna Wiśniewska';
      case 'Jan':
        personId = 'person_jan';
        personDisplayName = 'Jan';
      case 'Maria':
        personId = 'person_maria';
        personDisplayName = 'Maria Kowalska';
      case 'Piotr':
        personId = 'person_piotr';
        personDisplayName = 'Piotr Zieliński';
      default:
        if (personName != null && personName!.isNotEmpty) {
          personId ??= 'person_${personName!.toLowerCase()}';
          personDisplayName ??= personName;
        }
    }
  }

  bool get hasPerson =>
      personName != null && personName!.trim().isNotEmpty;
}
