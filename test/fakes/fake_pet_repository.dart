import 'package:flutter/foundation.dart';
import 'package:pocketkin/data/repositories/pet_repository.dart';
import 'package:pocketkin/domain/models/pet.dart';

class FakePetRepository extends ChangeNotifier implements PetRepository {
  FakePetRepository({
    List<Pet> initialPets = const [],
    String? activePetId,
    bool? hasInitializedFirstPet,
  })  : _pets = List<Pet>.of(initialPets),
        _activePetId = activePetId ??
            (initialPets.isNotEmpty ? initialPets.first.id : null),
        _hasInitializedFirstPet =
            hasInitializedFirstPet ?? initialPets.isNotEmpty;

  List<Pet> _pets;
  String? _activePetId;
  bool _hasInitializedFirstPet;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  String? get activePetId => _activePetId;

  @override
  Pet? get activePet => _activePetId == null ? null : findById(_activePetId!);

  @override
  bool get hasInitializedFirstPet => _hasInitializedFirstPet;

  @override
  Pet? findById(String petId) {
    for (final pet in _pets) {
      if (pet.id == petId) return pet;
    }
    return null;
  }

  @override
  bool isNameTaken(String name) {
    final normalized = name.trim().toLowerCase();
    return _pets.any((pet) => pet.name.trim().toLowerCase() == normalized);
  }

  @override
  Future<void> load() async {}

  @override
  Future<void> selectPet(String petId) async {
    if (findById(petId) == null) return;
    _activePetId = petId;
    notifyListeners();
  }

  @override
  Future<void> addPet(Pet pet) async {
    _pets = [..._pets, pet];
    _hasInitializedFirstPet = true;
    _activePetId ??= pet.id;
    notifyListeners();
  }

  @override
  Future<void> updatePet(Pet pet) async {
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index == -1) return;
    final updated = List<Pet>.of(_pets);
    updated[index] = pet;
    _pets = updated;
    notifyListeners();
  }

  @override
  Future<void> updateAllPets(List<Pet> updatedPets) async {
    _pets = List<Pet>.of(updatedPets);
    if (_activePetId == null || findById(_activePetId!) == null) {
      _activePetId = _pets.isNotEmpty ? _pets.first.id : null;
    }
    notifyListeners();
  }

  @override
  Future<void> removePet(String petId) async {
    _pets = _pets.where((p) => p.id != petId).toList();
    if (_activePetId == petId) {
      _activePetId = _pets.isNotEmpty ? _pets.first.id : null;
    }
    notifyListeners();
  }
}