import 'dart:ui';

abstract final class AppColors {
  static const transparent = Color(0x00000000);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
  static const red = Color(0xFFFF0000);
  static const white70 = Color(0xB3FFFFFF);

  static const lightSurfaceContainer = Color(0xFFF2F2F2);
  static const darkSurfaceContainer = Color(0xFF202020);
  static const lightOutline = Color(0xFFDADADA);
  static const darkOutline = Color(0xFF666666);

  /// The lines between posts, rows and bars. See-through, so that they stay as
  /// faint on a card or a sheet as on the page.
  static const lightLine = Color(0x1A000000);
  static const darkLine = Color(0x26FFFFFF);

  /// Bottom sheets and dialogs, as on Instagram: a slate gray in dark mode
  /// (sampled from its comments sheet) and white in light mode.
  static const darkSheet = Color(0xFF1B1C21);
  static const darkSheetContainer = Color(0xFF2A2B31);
  static const lightSheet = white;

  /// The short bar at the top of a bottom sheet.
  static const darkSheetHandle = Color(0xFFA8A8AE);
  static const lightSheetHandle = Color(0xFFC7C7CC);

  /// Placeholder text. Solid, because translucent Persian text shows darker
  /// patches where the joined letters overlap.
  static const placeholderOnDark = Color(0xFF9E9E9E);
  static const placeholderOnLight = Color(0xFF757575);
  static const bottomNavHighlight = Color(0xFF26292E);

  static const skeletonLightBase = Color(0xFFE5E5E5);
  static const skeletonLightHighlight = Color(0xFFF8F8F8);
  static const skeletonDarkBase = Color(0xFF2B2B2B);
  static const skeletonDarkHighlight = Color(0xFF454545);

  static const cartThumbnail = Color(0xFFEFF3F4);
  static const walletCredit = Color(0xFF00D600);
  static const walletPending = Color(0xFFFFB000);

  /// The wallet's large panel, dark in both themes: its colour at the top and
  /// at the bottom, and the tiles and buttons on it.
  static const walletPanelTop = Color(0xFF38383B);
  static const walletPanelBottom = Color(0xFF19191B);
  static const walletPanelTile = Color(0x14FFFFFF);
  static const walletPanelEdge = Color(0x1FFFFFFF);
  static const walletPanelMuted = Color(0xFFABABB0);

  /// The work timer's track, on the wallet's panel, and the work that goes over
  /// the ordered time.
  static const workTimerTrack = Color(0x1FFFFFFF);
  static const workTimerExtra = walletPending;

  /// The lights behind the illustrations of the login pages, in the colours
  /// of the illustrations, and the boxes of a code that was right.
  static const authCoral = Color(0xFFFF5964);
  static const authLime = Color(0xFFE6FF00);
  static const authAmber = Color(0xFFF5A300);
  static const authAccepted = authorOnline;

  static const chatOwnBubble = profileFollow;
  static const destructive = Color(0xFFED4956);
  static const photoScrim = Color(0x59000000);
  static const notificationBadge = Color(0xFFFF0000);
  static const cartBadge = Color(0xFFFF2020);
  static const stockBadgeBackground = Color(0xFFFFEEEE);
  static const authorOnline = Color(0xFF00CB28);

  /// The single post page's floating price bar, dark in both themes, and the
  /// quantity pill inside it.
  static const postBar = Color(0xFF262626);
  static const postBarControl = Color(0xFF424242);

  static const profileFollow = Color(0xFF4C5BFF);
  static const mapPin = Color(0xFF85868E);

  /// The maps: the land in each theme with the lines on it while its pictures
  /// load, and the thin edge of the cards and buttons floating over it.
  static const mapLandDark = Color(0xFF222225);
  static const mapLandLight = Color(0xFFF1F0EF);
  static const mapGridDark = Color(0xFF2E2E32);
  static const mapGridLight = Color(0xFFE5E4E2);
  static const mapEdgeDark = Color(0xFF3A3B42);
  static const mapEdgeLight = Color(0xFFE4E4E6);
  static const mapPinRingDark = Color(0xFF55565E);
  static const profileMessageBackground = Color(0xFFE7E7E7);
  static const analyticsOnline = Color(0xFF00C83C);

  static const analyticsPurple = Color(0xFF9C83FF);
  static const analyticsGold = Color(0xFFFFBC00);
  static const analyticsBlue = Color(0xFF009CFF);
  static const analyticsPink = Color(0xFFFFA4DC);
  static const analyticsOrders = Color(0xFF2F80ED);

  static const callEnd = Color(0xFFFF454D);
  static const callAccept = Color(0xFF31EF73);
  static const callMessage = Color(0xFFFFD447);
  static const videoPlaceholder = Color(0xFF333333);
  static const videoGradientTop = Color(0x44000000);
  static const videoGradientBottom = Color(0xCC000000);
  static const videoBackButton = Color(0x55000000);
  static const videoSwitchButton = Color(0x66000000);

  static const pdfBadge = Color(0xFFEE5969);
  static const videoBadge = Color(0xFFA64CE6);
}
