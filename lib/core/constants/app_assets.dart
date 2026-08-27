/// Website image assets from https://glow-wax.vercel.app/
class AppAssets {
  AppAssets._();

  static const String logo = 'assets/images/logo.png';
  static const String background = 'assets/images/background.png';
  static const String salon = 'assets/images/salon.png';
  static const String spa = 'assets/images/spa.png';
  static const String tattoo = 'assets/images/tattoo.jpeg';
  static const String beauty = 'assets/images/beauty.jpeg';
  static const String grooming = 'assets/images/grooming.jpg';
  static const String wellness = 'assets/images/wellness.jpeg';
  static const String partnerHero = 'assets/images/partner_hero.jpg';
  static const String playstore = 'assets/images/playstore.png';
  static const String appleLogo = 'assets/images/apple_logo.png';

  static const List<({String title, String image})> serviceCategories = [
    (title: 'Salon', image: salon),
    (title: 'Spa', image: spa),
    (title: 'Tattoo', image: tattoo),
    (title: 'Beauty', image: beauty),
    (title: 'Grooming', image: grooming),
    (title: 'Wellness', image: wellness),
  ];
}
