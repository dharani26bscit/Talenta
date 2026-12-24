import '../core/storage/file_local_storage.dart';
import '../core/storage/local_storage_service.dart';
import '../core/theme/theme_controller.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/explore/data/datasources/local_explore_data_source.dart';
import '../features/explore/data/repositories/explore_repository_impl.dart';
import '../features/explore/presentation/controllers/explore_controller.dart';
import '../features/home/data/datasources/local_home_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/presentation/controllers/home_controller.dart';
import '../features/messages/data/datasources/local_messages_data_source.dart';
import '../features/messages/data/repositories/messages_repository_impl.dart';
import '../features/messages/presentation/controllers/messages_controller.dart';
import '../features/notifications/data/datasources/local_notifications_data_source.dart';
import '../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../features/notifications/presentation/controllers/notifications_controller.dart';
import '../features/profile/data/datasources/local_profile_data_source.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/presentation/controllers/profile_controller.dart';
import '../features/requests/data/datasources/local_requests_data_source.dart';
import '../features/requests/data/repositories/requests_repository_impl.dart';
import '../features/requests/presentation/controllers/requests_controller.dart';

/// Composition root assembling offline storage, repositories, and controllers.
class AppDependencies {
  AppDependencies({
    required this.storage,
    required this.authController,
    required this.themeController,
    required this.homeController,
    required this.exploreController,
    required this.requestsController,
    required this.messagesController,
    required this.notificationsController,
    required this.profileController,
  });

  factory AppDependencies.create({
    LocalStorageService? storage,
    bool initialSignedIn = false,
  }) {
    final localStorage = storage ?? FileLocalStorage();

    final homeRepository = HomeRepositoryImpl(
      LocalHomeDataSource(storage: localStorage),
    );
    final exploreRepository = ExploreRepositoryImpl(
      LocalExploreDataSource(storage: localStorage),
    );
    final requestsRepository = RequestsRepositoryImpl(
      LocalRequestsDataSource(storage: localStorage),
    );
    final messagesRepository = MessagesRepositoryImpl(
      LocalMessagesDataSource(storage: localStorage),
    );
    final notificationsRepository = NotificationsRepositoryImpl(
      LocalNotificationsDataSource(storage: localStorage),
    );
    final profileRepository = ProfileRepositoryImpl(
      LocalProfileDataSource(storage: localStorage),
    );

    return AppDependencies(
      storage: localStorage,
      authController: AuthController(
        storage: localStorage,
        initialSignedIn: initialSignedIn,
      )..load(),
      themeController: ThemeController(storage: localStorage)..load(),
      homeController: HomeController(homeRepository)..load(),
      exploreController: ExploreController(exploreRepository)..load(),
      requestsController: RequestsController(requestsRepository)..load(),
      messagesController: MessagesController(messagesRepository)..load(),
      notificationsController: NotificationsController(
        notificationsRepository,
      )..load(),
      profileController: ProfileController(profileRepository)..load(),
    );
  }

  final LocalStorageService storage;
  final AuthController authController;
  final ThemeController themeController;
  final HomeController homeController;
  final ExploreController exploreController;
  final RequestsController requestsController;
  final MessagesController messagesController;
  final NotificationsController notificationsController;
  final ProfileController profileController;

  void dispose() {
    authController.dispose();
    themeController.dispose();
    homeController.dispose();
    exploreController.dispose();
    requestsController.dispose();
    messagesController.dispose();
    notificationsController.dispose();
    profileController.dispose();
  }
}
