import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:routemaster/routemaster.dart';

import 'package:trufi_core/base/models/map_provider_collection/trufi_map_definition.dart';
import 'package:trufi_core/base/models/transit_route/transit_route.dart';
import 'package:trufi_core/base/pages/transport_list/transport_list_detail/transport_list_detail.dart';
import 'package:trufi_core/base/pages/transport_list/widgets/tile_transport.dart';
import 'package:trufi_core/base/providers/transit_route/route_transports_cubit/route_transports_cubit.dart';
import 'package:trufi_core/base/translations/trufi_base_localizations.dart';
import 'package:trufi_core/base/widgets/alerts/fetch_error_handler.dart';

class TransportList extends StatefulWidget {
  static const String route = "/TransportList";
  final Widget Function(BuildContext) drawerBuilder;
  final MapTransportProvider mapTransportProvider;
  final MapRouteEditorProvider mapRouteEditorProvider;

  const TransportList({
    super.key,
    required this.drawerBuilder,
    required this.mapTransportProvider,
    required this.mapRouteEditorProvider,
  });

  @override
  State<TransportList> createState() => _TransportListState();
}

class _TransportListState extends State<TransportList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((duration) {
      loadRoute();
      context.read<RouteTransportsCubit>().filterTransports("");
    });
  }

  @override
  void didUpdateWidget(covariant TransportList oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((duration) {
      loadRoute();
    });
  }

  void loadRoute() {
    final transportListId = RouteData.of(context).queryParameters['id'];
    if (transportListId != null) {
      TransportListDetail.showRouteDetails(
        context,
        id: Uri.decodeQueryComponent(transportListId),
        mapTransportProvider: widget.mapTransportProvider.rebuild(),
        mapRouteEditorProvider: widget.mapRouteEditorProvider,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final localization = TrufiBaseLocalization.of(context);
    final routeTransportsCubit = context.watch<RouteTransportsCubit>();
    final routeTransportsState = routeTransportsCubit.state;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Expanded(
              child: TextField(
                controller: null,
                autofocus: true,
                autocorrect: false,
                onChanged: (onChanged) {
                  routeTransportsCubit.filterTransports(
                    onChanged.trim().toLowerCase(),
                  );
                },
                style: const TextStyle(
                  color: Colors.white,
                ),
                decoration: InputDecoration(
                  hintText: MaterialLocalizations.of(context).searchFieldLabel,
                  hintStyle: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (!routeTransportsState.isLoading)
            IconButton(
              onPressed: () {
                routeTransportsCubit.refresh().catchError(
                    (error) => onFetchError(context, error as Exception));
              },
              icon: const Icon(Icons.refresh),
            ),
          const SizedBox(width: 10),
        ],
      ),
      drawer: widget.drawerBuilder(context),
      body: Stack(
        children: [
          if (routeTransportsState.filterTransports.isEmpty &&
              !routeTransportsState.isLoading)
            Center(
              child: Text(
                localization.commonNoResults,
                style: theme.textTheme.bodyLarge,
              ),
            )
          else
            Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              trackVisibility: true,
              interactive: true,
              thickness: 8.0,
              child: Builder(
                builder: (context) {
                  // Agrupar por shortName para eliminar duplicados visuales
                  final Map<String, List<TransitRoute>> groupedRoutes = {};
                  for (var transport in routeTransportsState.filterTransports) {
                    final key = transport.route?.shortName ?? transport.code;
                    groupedRoutes.putIfAbsent(key, () => []).add(transport);
                  }
                  
                  // Convertir a lista de representantes (uno por línea)
                  final uniqueRoutes = groupedRoutes.values
                      .map((group) => group.first)
                      .toList();
                  
                  return ListView.builder(
                    controller: _scrollController,
                    itemCount: uniqueRoutes.length,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
                    itemBuilder: (buildContext, index) {
                      final TransitRoute transport = uniqueRoutes[index];
                      final lineNumber = transport.route?.shortName ?? transport.code;
                      final allPatterns = groupedRoutes[lineNumber]!;
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        child: TileTransport(
                          patternOtp: transport,
                          onTap: () {
                            // Si hay múltiples patterns (ida/vuelta), mostrar diálogo
                            if (allPatterns.length > 1) {
                              showDialog(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: Text('Línea $lineNumber'),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: allPatterns.map((pattern) {
                                      final isIda = pattern.name.toLowerCase().contains('ida');
                                      return ListTile(
                                        leading: Icon(
                                          isIda ? Icons.arrow_forward : Icons.arrow_back,
                                          color: pattern.route?.backgroundColor,
                                        ),
                                        title: Text(pattern.name),
                                        onTap: () {
                                          Navigator.pop(dialogContext);
                                          // Navegar al detalle con el pattern específico seleccionado
                                          TransportListDetail.showRouteDetails(
                                            context,
                                            id: pattern.id,
                                            mapTransportProvider: widget.mapTransportProvider.rebuild(),
                                            mapRouteEditorProvider: widget.mapRouteEditorProvider,
                                          );
                                        },
                                      );
                                    }).toList(),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(dialogContext),
                                      child: Text(localization.commonCancel),
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              // Solo un pattern, ir directo
                              TransportListDetail.showRouteDetails(
                                context,
                                id: transport.id,
                                mapTransportProvider: widget.mapTransportProvider.rebuild(),
                                mapRouteEditorProvider: widget.mapRouteEditorProvider,
                              );
                            }
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          if (routeTransportsState.isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }
}
