import 'package:flutter/material.dart';
import 'package:trufi_core/base/blocs/map_configuration/map_configuration_cubit.dart';
import 'package:trufi_core/base/models/trufi_latlng.dart';
import 'package:trufi_core/base/utils/certificates_letsencrypt_android.dart';
import 'package:trufi_core/base/utils/graphql_client/hive_init.dart';
import 'package:trufi_core/base/widgets/drawer/menu/social_media_item.dart';
import 'package:trufi_core/base/widgets/screen/lifecycle_reactor_notification.dart';
import 'package:trufi_core/default_values.dart';
import 'package:trufi_core/trufi_core.dart';
import 'package:trufi_core/trufi_router.dart';

import 'config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CertificatedLetsencryptAndroid.workAroundCertificated();
  await initHiveForFlutter();
  
  runApp(
    TrufiApp(
      appNameTitle: AppConfig.appName,
      blocProviders: [
        ...DefaultValues.blocProviders(
          // Endpoints de nuestro backend
          otpEndpoint: AppConfig.otpEndpoint,
          otpGraphqlEndpoint: AppConfig.graphqlEndpoint,
          
          // Configuración del mapa centrado en Santa Cruz
          mapConfiguration: MapConfiguration(
            center: const TrufiLatLng(
              AppConfig.centerLat,
              AppConfig.centerLon,
            ),
          ),
          
          // Búsqueda de lugares (assets locales + photon)
          searchAssetPath: "assets/data/search.json",
          photonUrl: AppConfig.photonUrl,
          
          // Parámetros extra para búsqueda
          querySearchParameters: {
            'bbox': AppConfig.searchBbox,
          },
        ),
      ],
      trufiRouter: TrufiRouter(
        routerDelegate: DefaultValues.routerDelegate(
          appName: AppConfig.appName,
          cityName: AppConfig.cityName,
          countryName: AppConfig.countryName,
          
          // Imagen de fondo del drawer
          backgroundImageBuilder: (_) {
            return Image.asset(
              'assets/images/drawer-bg.jpg',
              fit: BoxFit.cover,
            );
          },
          
          // URLs de contacto (sin redes sociales)
          urlFeedback: '',  // Vacío para ocultar botón de feedback
          emailContact: AppConfig.emailContact,
          urlShareApp: AppConfig.urlShareApp,
          
          // URI base para compartir rutas
          shareBaseUri: Uri(
            scheme: "https",
            host: "transportesc.bo",
          ),
          
          // Notificaciones (deshabilitado por ahora)
          // lifecycleReactorHandler: LifecycleReactorNotifications(
          //   url: 'https://transportesc.bo/notifications.json',
          // ),
        ),
      ),
    ),
  );
}
