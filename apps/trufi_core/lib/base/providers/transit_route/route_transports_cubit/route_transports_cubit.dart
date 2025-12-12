import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:collection/collection.dart';

import 'package:trufi_core/base/models/transit_route/transit_route.dart';

import '../repository/hive_local_repository.dart';
import '../repository/local_repository.dart';
import '../services/route_transports_service.dart';

part 'route_transports_state.dart';

class RouteTransportsCubit extends Cubit<RouteTransportsState> {
  final RouteTransportsLocalRepository localRepository =
      RouteTransportsHiveLocalRepository();
  final RouteTransportsServices routeTransportsRepository;

  RouteTransportsCubit(String otpEndpoint)
      : routeTransportsRepository = RouteTransportsServices(otpEndpoint),
        super(const RouteTransportsState()) {
    load().catchError((error) {});
  }

  Future<void> load() async {
    if (state.transports.isNotEmpty) return;
    await localRepository.loadRepository();
    final transports = await localRepository.getTransports();
    emit(state.copyWith(transports: transports, filterTransports: transports));
    if (state.transports.isNotEmpty) return;
    await refresh();
  }

  Future<void> refresh() async {
    emit(state.copyWith(isLoading: true));
    try {
      final transports = await routeTransportsRepository.fetchPatterns();
      
      // Agrupar por línea (shortName) para luego filtrar duplicados en UI
      final Map<String, List<TransitRoute>> groupedByLine = {};
      for (var transport in transports) {
        final lineNumber = transport.route?.shortName ?? transport.code;
        if (!groupedByLine.containsKey(lineNumber)) {
          groupedByLine[lineNumber] = [];
        }
        groupedByLine[lineNumber]!.add(transport);
      }
      
      // Para la UI, mostrar solo UNO por línea (preferir "ida")
      final uniqueForUI = <TransitRoute>[];
      for (var linePatterns in groupedByLine.values) {
        // Buscar pattern "ida" primero, si no usar el primero disponible
        final preferredPattern = linePatterns.firstWhere(
          (p) => p.name.toLowerCase().contains('ida'),
          orElse: () => linePatterns.first,
        );
        uniqueForUI.add(preferredPattern);
      }
      
      // Ordenar por número de línea
      uniqueForUI.sort((a, b) {
        int res = -1;
        final aShortName = int.tryParse(a.route?.shortName ?? '');
        final bShortName = int.tryParse(b.route?.shortName ?? '');
        if (aShortName != null && bShortName != null) {
          res = aShortName.compareTo(bShortName);
        } else if (aShortName == null && bShortName == null) {
          res = a.route?.shortName?.compareTo(b.route?.shortName ?? '') ?? 1;
        } else if (aShortName != null) {
          res = 1;
        }
        return res;
      });
      
      emit(state.copyWith(
        transports: transports, // TODOS los patterns (incluye ida Y vuelta)
        filterTransports: uniqueForUI, // Solo uno por línea para UI
        isLoading: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoading: false));
      rethrow;
    }
    await localRepository.saveTransports(state.transports);
  }
  
  /// Obtiene todos los patterns de una línea específica (ida y vuelta)
  List<TransitRoute> getPatternsForLine(String lineNumber) {
    return state.transports
        .where((t) => t.route?.shortName == lineNumber)
        .toList();
  }

  Future<TransitRoute> fetchDataPattern(TransitRoute pattern) async {
    if (pattern.geometry != null) return pattern;
    emit(state.copyWith(isGeometryLoading: true));
    final newPattern =
        await routeTransportsRepository.fetchDataPattern(pattern.id);
    final newPatterns = _updateItem(state.transports, pattern, newPattern);
    emit(
      state.copyWith(
        transports: newPatterns,
        isGeometryLoading: false,
      ),
    );
    await localRepository.saveTransports(newPatterns);
    return pattern.copyWith(
      geometry: newPattern.geometry,
      stops: newPattern.stops,
    );
  }
  
  /// Fetch pattern geometry usando un ID específico (ej: pattern:8:ida o pattern:8:vuelta)
  Future<TransitRoute> fetchDataPatternById(String patternId) async {
    print('📡 [fetchDataPatternById] Iniciando con ID: $patternId');
    emit(state.copyWith(isGeometryLoading: true));
    
    // Buscar el pattern en el estado por ID exacto
    TransitRoute? pattern = state.transports.firstWhereOrNull(
      (element) => element.id == patternId,
    );
    
    print('📡 [fetchDataPatternById] Pattern en estado: ${pattern?.id ?? "NO ENCONTRADO"}');
    print('📡 [fetchDataPatternById] Total patterns en estado: ${state.transports.length}');
    
    // Si ya tiene geometría, devolverlo (YA DEBERÍA ESTAR INVERTIDO SI ES :vuelta)
    if (pattern != null && pattern.geometry != null) {
      print('✅ [fetchDataPatternById] Pattern ya tiene geometría (${pattern.geometry!.length} puntos), devolviendo cache');
      print('   - Primer punto: ${pattern.geometry!.first.latitude},${pattern.geometry!.first.longitude}');
      print('   - Último punto: ${pattern.geometry!.last.latitude},${pattern.geometry!.last.longitude}');
      emit(state.copyWith(isGeometryLoading: false));
      return pattern;
    }
    
    print('📡 [fetchDataPatternById] Fetching desde backend con ID: $patternId');
    
    // Fetch desde backend con el ID específico (incluye :ida/:vuelta)
    final newPattern = await routeTransportsRepository.fetchDataPattern(patternId);
    
    print('✅ [fetchDataPatternById] Backend response:');
    print('   - ID: ${newPattern.id}');
    print('   - Name: ${newPattern.name}');
    print('   - Code: ${newPattern.code}');
    print('   - Geometry: ${newPattern.geometry?.length ?? 0} puntos');
    print('   - Stops: ${newPattern.stops?.length ?? 0} stops');
    print('   - Route: ${newPattern.route?.shortName ?? "null"}');
    
    // Si el pattern estaba en el estado, actualizarlo
    if (pattern != null) {
      print('📡 [fetchDataPatternById] Actualizando pattern existente en estado');
      final newPatterns = _updateItem(state.transports, pattern, newPattern);
      emit(
        state.copyWith(
          transports: newPatterns,
          isGeometryLoading: false,
        ),
      );
      await localRepository.saveTransports(newPatterns);
    } else {
      print('⚠️  [fetchDataPatternById] Pattern NO estaba en estado, solo devolviendo sin actualizar');
      emit(state.copyWith(isGeometryLoading: false));
    }
    
    return newPattern;
  }

  List<TransitRoute> _updateItem(
    List<TransitRoute> list,
    TransitRoute oldLocation,
    TransitRoute newLocation,
  ) {
    final tempList = [...list];
    final int index = tempList.indexOf(oldLocation);
    if (index != -1) {
      tempList.replaceRange(index, index + 1, [
        oldLocation.copyWith(
          geometry: newLocation.geometry,
          stops: newLocation.stops,
        )
      ]);
    }
    return tempList;
  }

  void filterTransports(String query) {
    if (query == "") {
      emit(
        state.copyWith(
          filterTransports: state.transports,
        ),
      );
    } else {
      final newFilterTransports = state.transports
          .where((element) =>
              "${element.name.toLowerCase()} ${element.route!.longNameData.toLowerCase()}"
                  .contains(query))
          .toList();

      emit(
        state.copyWith(
          filterTransports: newFilterTransports,
        ),
      );
    }
  }
}
