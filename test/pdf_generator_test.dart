import 'package:flutter_test/flutter_test.dart';
import 'package:mone_nguema/data/seed.dart';
import 'package:mone_nguema/services/payroll.dart';
import 'package:mone_nguema/services/pdf_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('generatePayslip produit un PDF non vide pour le témoin A (2125€)', () async {
    final employe = Seed.employees.firstWhere((e) => e.id == 'A');
    final octets = await PdfGenerator.generatePayslip(employe, PayrollService.temoinA);
    expect(octets.length, greaterThan(1000));
    expect(String.fromCharCodes(octets.take(5)), '%PDF-');
  });
}
