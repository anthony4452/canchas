import 'package:flutter/material.dart';

/// Servicio global que notifica cuando hay cambios en los datos
class AppState extends ChangeNotifier {
  static final AppState _instance = AppState._internal();

  factory AppState() {
    return _instance;
  }

  AppState._internal();

  /// Notifica que los datos han cambiado
  void notifyDataChanged() {
    notifyListeners();
  }

  /// Notifica que se agregó una cancha
  void onCanchaAdded() {
    notifyDataChanged();
  }

  /// Notifica que se editó una cancha
  void onCanchaEdited() {
    notifyDataChanged();
  }

  /// Notifica que se eliminó una cancha
  void onCanchaDeleted() {
    notifyDataChanged();
  }

  /// Notifica que se agregó un cliente
  void onClienteAdded() {
    notifyDataChanged();
  }

  /// Notifica que se editó un cliente
  void onClienteEdited() {
    notifyDataChanged();
  }

  /// Notifica que se eliminó un cliente
  void onClienteDeleted() {
    notifyDataChanged();
  }

  /// Notifica que se agregó una reserva
  void onReservaAdded() {
    notifyDataChanged();
  }

  /// Notifica que se editó una reserva
  void onReservaEdited() {
    notifyDataChanged();
  }

  /// Notifica que se eliminó una reserva
  void onReservaDeleted() {
    notifyDataChanged();
  }

  /// Notifica que se agregó un pago
  void onPagoAdded() {
    notifyDataChanged();
  }

  /// Notifica que se editó un pago
  void onPagoEdited() {
    notifyDataChanged();
  }

  /// Notifica que se eliminó un pago
  void onPagoDeleted() {
    notifyDataChanged();
  }
}
