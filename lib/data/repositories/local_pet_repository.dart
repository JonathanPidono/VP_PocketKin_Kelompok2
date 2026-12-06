import 'package:flutter/foundation.dart';

import '../../domain/models/pet.dart';
import '../services/storage_service.dart';
import 'pet_repository.dart';

class LocalPetRepository extends ChangeNotifier implements PetRepository {
  LocalPetRepository(this._storage);

  final StorageService _storage;

  List<Pet> _pets = [];
  String? _activePetId;
  bool _hasInitializedFirstPet = false;

  @override
  List<Pet> get pets => List.unmodifiable(_pets);

  @override
  String? get activePetId => _activePetId;

  @override
  Pet? get activePet {
    if (_activePetId == null) return null;
    return findById(_activePetId!);
  }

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
  Future<void> load() async {
    final rawPets = _storage.readJsonList(StorageKeys.pets);
    if (rawPets != null) {
      _hasInitializedFirstPet = true;
      _pets = rawPets.map(Pet.fromJson).toList();
    } else {
      _hasInitializedFirstPet = false;
      _pets = [];
    }

    final savedActiveId = _storage.readString(StorageKeys.activePetId);
    if (savedActiveId != null && findById(savedActiveId) != null) {
      _activePetId = savedActiveId;
    } else {
      _activePetId = _pets.isNotEmpty ? _pets.first.id : null;
    }

    notifyListeners();
  }

  @override
  Future<void> selectPet(String petId) async {
    if (findById(petId) == null) return;
    _activePetId = petId;
    await _persistActivePetId();
    notifyListeners();
  }

  @override
  Future<void> addPet(Pet pet) async {
    _pets = [..._pets, pet];
    _hasInitializedFirstPet = true;
    _activePetId ??= pet.id;
    await _persistAll();
    notifyListeners();
  }

  @override
  Future<void> updatePet(Pet pet) async {
    final index = _pets.indexWhere((p) => p.id == pet.id);
    if (index == -1) return;

    final updated = List<Pet>.of(_pets);
    updated[index] = pet;
    _pets = updated;

    await _persistPets();
    notifyListeners();
  }

  @override
  Future<void> updateAllPets(List<Pet> updatedPets) async {
    _pets = List<Pet>.of(updatedPets);
    if (_activePetId == null || findById(_activePetId!) == null) {
      _activePetId = _pets.isNotEmpty ? _pets.first.id : null;
    }
    await _persistAll();
    notifyListeners();
  }

  @override
  Future<void> removePet(String petId) async {
    _pets = _pets.where((p) => p.id != petId).toList();
    if (_activePetId == petId) {
      _activePetId = _pets.isNotEmpty ? _pets.first.id : null;
    }
    await _persistAll();
    notifyListeners();
  }

  Future<void> _persistPets() async {
    await _storage.writeJsonList(
      StorageKeys.pets,
      _pets.map((p) => p.toJson()).toList(),
    );
  }

  Future<void> _persistActivePetId() async {
    if (_activePetId == null) {
      await _storage.remove(StorageKeys.activePetId);
    } else {
      await _storage.writeString(StorageKeys.activePetId, _activePetId!);
    }
  }

  Future<void> _persistAll() async {
    await _persistPets();
    await _persistActivePetId();
  }
}