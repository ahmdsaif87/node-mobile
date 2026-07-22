String formatRupiah(double value) {
  final intVal = value.toInt().abs();
  final str = intVal.toString();
  final buffer = StringBuffer();
  int count = 0;
  for (int i = str.length - 1; i >= 0; i--) {
    if (count > 0 && count % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
    count++;
  }
  final result = buffer.toString().split('').reversed.join();
  return 'Rp $result';
}
