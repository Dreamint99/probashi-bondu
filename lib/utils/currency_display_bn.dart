/// মুদ্রা কোড → বাংলা একক নাম (ড্যাশবোর্ডে ইংরেজি মিশ্রণ এড়াতে)।
String currencyUnitBn(String code) {
  switch (code.toUpperCase()) {
    case 'USD':
      return 'মার্কিন ডলার';
    case 'EUR':
      return 'ইউরো';
    case 'GBP':
      return 'পাউন্ড';
    case 'BDT':
      return 'টাকা';
    case 'QAR':
      return 'কাতারি রিয়াল';
    case 'SAR':
      return 'সৌদি রিয়াল';
    case 'AED':
      return 'দিরহাম';
    case 'KWD':
      return 'কুয়েতি দিনার';
    case 'OMR':
      return 'ওমানি রিয়াল';
    case 'BHD':
      return 'বাহরাইনি দিনার';
    case 'MYR':
      return 'রিঙ্গিত';
    case 'SGD':
      return 'সিঙ্গাপুর ডলার';
    case 'JPY':
      return 'ইয়েন';
    case 'KRW':
      return 'ওন';
    case 'CAD':
      return 'কানাডিয়ান ডলার';
    case 'AUD':
      return 'অস্ট্রেলিয়ান ডলার';
    case 'INR':
      return 'রুপি';
    case 'PKR':
      return 'পাকিস্তানি রুপি';
    case 'NPR':
      return 'নেপালি রুপি';
    default:
      return code;
  }
}
