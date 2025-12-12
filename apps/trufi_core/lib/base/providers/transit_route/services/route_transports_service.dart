// ignore: depend_on_referenced_packages
import 'package:gql/language.dart';
import 'package:graphql/client.dart';

import 'package:trufi_core/base/models/transit_route/stops.dart';
import 'package:trufi_core/base/models/transit_route/transit_route.dart';
import 'package:trufi_core/base/models/trufi_latlng.dart';
import 'package:trufi_core/base/utils/graphql_client/graphql_client.dart';

import '../services/patter_queries.dart' as pattern_query;

class RouteTransportsServices {
  final GraphQLClient client;

  RouteTransportsServices(String endpoint) : client = getClient(endpoint);

  Future<List<TransitRoute>> fetchPatterns() async {
    final WatchQueryOptions listPatterns = WatchQueryOptions(
      document: parseString(pattern_query.allPatterns),
      fetchResults: true,
      fetchPolicy: FetchPolicy.networkOnly,
    );
    final dataListPatterns = await client.query(listPatterns);
    if (dataListPatterns.hasException && dataListPatterns.data == null) {
      throw dataListPatterns.exception!.graphqlErrors.isNotEmpty
          ? Exception("Bad request")
          : Exception("Error connection");
    }
    final patterns = dataListPatterns.data!['patterns']
        ?.map<TransitRoute>((dynamic json) =>
            TransitRoute.fromJson(json as Map<String, dynamic>))
        ?.toList() as List<TransitRoute>;

    return patterns;
  }

  Future<TransitRoute> fetchDataPattern(String idStop) async {
    print('🌐 [RouteTransportsService] fetchDataPattern - ID solicitado: $idStop');
    
    final WatchQueryOptions pattern = WatchQueryOptions(
      document: parseString(pattern_query.dataPattern),
      fetchResults: true,
      fetchPolicy: FetchPolicy.networkOnly,
      variables: <String, dynamic>{
        'id': idStop,
      },
    );
    final dataPattern = await client.query(pattern);
    if (dataPattern.hasException && dataPattern.data == null) {
      print('❌ [RouteTransportsService] GraphQL Error: ${dataPattern.exception}');
      throw dataPattern.exception!.graphqlErrors.isNotEmpty
          ? Exception("Bad request")
          : Exception("Error connection");
    }
    final stopData = TransitRoute.fromJson(
        dataPattern.data!['pattern'] as Map<String, dynamic>);

    print('🌐 [RouteTransportsService] Backend response recibido:');
    print('   - ID recibido: ${stopData.id}');
    print('   - Name: ${stopData.name}');
    print('   - Geometry original: ${stopData.geometry?.length ?? 0} puntos');

    // WORKAROUND: Si es pattern de VUELTA, invertir geometría
    List<TrufiLatLng>? geometry = stopData.geometry;
    if (idStop.contains(':vuelta') && geometry != null && geometry.isNotEmpty) {
      print('🔄 [RouteTransportsService] DETECTADO :vuelta - INVIRTIENDO geometría');
      print('   - Geometry ANTES inversión - Primer punto: ${geometry.first.latitude},${geometry.first.longitude}');
      print('   - Geometry ANTES inversión - Último punto: ${geometry.last.latitude},${geometry.last.longitude}');
      
      geometry = geometry.reversed.toList();
      
      print('   - Geometry DESPUÉS inversión - Primer punto: ${geometry.first.latitude},${geometry.first.longitude}');
      print('   - Geometry DESPUÉS inversión - Último punto: ${geometry.last.latitude},${geometry.last.longitude}');
    } else {
      print('➡️  [RouteTransportsService] Pattern NO contiene :vuelta - geometría sin cambios');
    }

    // For cities that don't use stops like Cochabamba (uses street intersection).
    // Workaround: remove the name of the adjacent stops that are repeated
    final newListStops = <Stop>[];
    if (stopData.stops != null && stopData.stops!.isNotEmpty) {
      newListStops.add(stopData.stops!.first);
      for (final stop in stopData.stops!) {
        if (stop.name != newListStops.last.name) {
          newListStops.add(stop);
        }
      }
    }

    print('🌐 [RouteTransportsService] Devolviendo TransitRoute:');
    print('   - Stops procesados: ${newListStops.length}');
    print('   - Geometry final: ${geometry?.length ?? 0} puntos');
    
    return stopData.copyWith(
      stops: newListStops,
      geometry: geometry, // Usar geometría (invertida si es vuelta)
    );
  }
}
