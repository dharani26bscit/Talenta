import '../core/theme/theme_controller.dart';
import '../features/explore/data/datasources/local_explore_data_source.dart';
import '../features/explore/data/repositories/explore_repository_impl.dart';
import '../features/explore/presentation/controllers/explore_controller.dart';
import '../features/home/data/datasources/local_home_data_source.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/presentation/controllers/home_controller.dart';
import '../features/profile/data/datasources/local_profile_data_source.dart';
import '../features/profile/data/repositories/profile_repository_impl.dart';
import '../features/profile/presentation/controllers/profile_controller.dart';
import '../features/requests/data/datasources/local_requests_data_source.dart';
import '../features/requests/data/repositories/requests_repository_impl.dart';
import '../features/requests/presentation/controllers/requests_controller.dart';

/// Composition root assembling repositories and controllers for the app.
class AppDependencies {
  AppDependencies({
    required this.themeController,
    required this.homeController,
    required this.exploreController,
    required this.requestsController,
    required this.profileController,
  });

  factory AppDependencies.create() {
    final homeRepository = HomeRepositoryImpl(LocalHomeDataSource());
    final exploreRepository = ExploreRepositoryImpl(LocalExploreDataSource());
    final requestsRepository = RequestsRepositoryImpl(
      LocalRequestsDataSource(),
    );
    final profileRepository = ProfileRepositoryImpl(LocalProfileDataSource());

    return AppDependencies(
      themeController: ThemeController(),
      homeController: HomeController(homeRepository)..load(),
      exploreController: ExploreController(exploreRepository)..load(),
      requestsController: RequestsController(requestsRepository)..load(),
      profileController: ProfileController(profileRepository)..load(),
    );
  }

  final ThemeController themeController;
  final HomeController homeController;
  final ExploreController exploreController;
  final RequestsController requestsController;
  final ProfileController profileController;

  void dispose() {
    themeController.dispose();
    homeController.dispose();
    exploreController.dispose();
    requestsController.dispose();
    profileController.dispose();
  }
}
