/// نصوص الواجهة بالعربي والإنجليزي. التبديل بيقلب الواجهة كلها
/// بما فيها الاتجاه وأسماء الصفحات والأقلام والشهور.
class S {
  const S(this.lang);
  final String lang;
  bool get en => lang == 'en';

  String get appName => en ? 'Color Your Day' : 'لوّن يومك';
  String get settings => en ? 'Settings' : 'الإعدادات';
  String get language => en ? 'Language' : 'اللغة';
  String get penStyle => en ? 'Pen style' : 'شكل الأقلام';
  String get chipPens => en ? 'Color buttons' : 'أزرار ملونة';
  String get realPens => en ? 'Real pens' : 'أقلام حقيقية';
  String get appearance => en ? 'Appearance' : 'المظهر';
  String get light => en ? 'Light' : 'وايت';
  String get dark => en ? 'Dark' : 'دارك';
  String get swipePages =>
      en ? 'Swipe between pages' : 'تبديل الصفحات بالتمرير';
  String get on => en ? 'On' : 'تشغيل';
  String get off => en ? 'Off' : 'إيقاف';
  String get appColor =>
      en ? 'App color - pick from all the colors' : 'لون التطبيق - اختار من كل الألوان';
  String get savedNote => en
      ? 'Changes here are saved right away and stay as you left them next time you open the app.'
      : 'أي تغيير هنا بيتحفظ على طول وبيفضل زي ما هو لما تفتح التطبيق تاني.';
  String get eraser => en ? 'Eraser' : 'ممحاة';
  String get days => en ? 'days' : 'يوم';
  String get hintReal => en
      ? 'Grab any pen with your finger, drag it over the squares to color, and let go - it returns to its place. The eraser drags and erases too.'
      : 'امسك أي قلم بصوبعك واسحبه فوق المربعات ولوّن، وسيبه هيرجع مكانه. الممحاة كمان بتتسحب وتمسح.';
  String get hintChips => en
      ? 'Pick a pen button, then tap a day square.'
      : 'اختار قلم من الأزرار، وبعدين دوّس على مربع اليوم.';
  String get noteSwipe => en
      ? 'Page names are at the top - swipe left or right to switch'
      : 'أسماء الصفحات فوق، واسحب يمين أو شمال لتبديلها';
  String get noteNoSwipe => en
      ? 'Switch pages from the buttons below'
      : 'بدّل الصفحات من الأزرار اللي تحت';
  String pageYear(String name, int year) => en
      ? '$name page - year $year - each year keeps its own colors'
      : 'صفحة «$name» - سنة $year - كل سنة بألوانها لوحدها';
  String get editPen => en ? 'Edit pen' : 'تعديل القلم';
  String get editPage => en ? 'Edit page name' : 'تعديل اسم الصفحة';
  String get addPen => en ? 'Add pen' : 'إضافة قلم';
  String get deletePen => en ? 'Delete pen' : 'حذف القلم';
  String get nameLabel => en ? 'Name' : 'الاسم';
  String get colorLabel => en ? 'Color' : 'اللون';
  String get save => en ? 'Save' : 'حفظ';
  String get cancel => en ? 'Cancel' : 'إلغاء';
  String get newPen => en ? 'New pen' : 'قلم جديد';
  String get checkUpdate => en ? 'Check for updates' : 'فحص التحديثات';
  String get version => en ? 'Version' : 'النسخة';
  String get upToDate =>
      en ? 'You are on the latest version.' : 'أنت على أحدث نسخة.';
  String updateAvailable(String v) =>
      en ? 'A new version $v is available.' : 'في نسخة جديدة $v متاحة.';
  String get updateNow => en ? 'Update now' : 'حدّث دلوقتي';
  String get later => en ? 'Later' : 'بعدين';
  String get downloading => en ? 'Downloading update…' : 'بينزّل التحديث…';
  String get installPermissionTitle =>
      en ? 'Install permission needed' : 'محتاج إذن التثبيت';
  String get installPermissionBody => en
      ? 'To install the update, allow installing apps from Color Your Day in Settings, then tap Update again.'
      : 'عشان التحديث يتثبت، فعّل السماح بتثبيت التطبيقات من «لوّن يومك» في الإعدادات، وبعدين دوس حدّث تاني.';
  String get openSettings => en ? 'Open settings' : 'افتح الإعدادات';
  String get todayWidget => en ? 'Color today' : 'لوّن النهاردة';
  String get monthWidget => en ? 'This month' : 'شبكة الشهر الحالي';

  List<String> get monthsShort => en
      ? const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec']
      : const ['ينا', 'فبر', 'مار', 'أبر', 'ماي', 'يون', 'يول', 'أغس', 'سبت', 'أكت', 'نوف', 'ديس'];

  List<String> get monthsFull => en
      ? const [
          'January', 'February', 'March', 'April', 'May', 'June',
          'July', 'August', 'September', 'October', 'November', 'December'
        ]
      : const [
          'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
          'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
        ];
}
