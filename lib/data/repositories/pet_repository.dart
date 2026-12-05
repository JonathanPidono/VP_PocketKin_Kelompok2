import 'package:flutter/foundation.dart';
import '../../domain/models/pet.dart';

abstract interface class PetRepository implements Listenable {
  List<Pet> get pets;
  String? get activePetId;
  Pet? get activePet;
  bool get hasInitializedFirstPet;

  Pet? findById(String petId);
  bool isNameTaken(String name);
  
  Future<void> load();
  Future<void> selectPet(String petId);
  Future<void> addPet(Pet pet);
  Future<void> updatePet(Pet pet);
  Future<void> updateAllPets(List<Pet> updatedPets);
  Future<void> removePet(String petId);
}
