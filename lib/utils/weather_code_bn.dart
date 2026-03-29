/// Open-Meteo WMO weathercode → সংক্ষিপ্ত বাংলা বিবরণ।
/// https://open-meteo.com/en/docs
String weatherConditionBn(int code) {
  if (code == 0) return 'পরিষ্কার আকাশ';
  if (code == 1) return 'প্রধানত পরিষ্কার';
  if (code == 2) return 'আংশিক মেঘলা';
  if (code == 3) return 'মেঘলা';
  if (code == 45 || code == 48) return 'কুয়াশা';
  if (code >= 51 && code <= 55) return 'হালকা বৃষ্টি';
  if (code == 56 || code == 57) return 'বরফ জমা বৃষ্টি';
  if (code >= 61 && code <= 65) return 'বৃষ্টি';
  if (code >= 66 && code <= 67) return 'শক্ত বৃষ্টি';
  if (code >= 71 && code <= 77) return 'তুষারপাত';
  if (code >= 80 && code <= 82) return 'সজোরে বৃষ্টি';
  if (code == 85 || code == 86) return 'তুষার ঝাপটা';
  if (code >= 95 && code <= 99) return 'বজ্রবিদ্যুৎসহ ঝড়';
  return 'পরিবর্তনশীল আবহাওয়া';
}
