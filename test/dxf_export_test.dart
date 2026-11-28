import 'package:civil_lab/utils/dxf_export.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds a standard ASCII DXF ENTITIES section', () {
    final dxf = buildDxf([
      const DxfLine(DxfPoint(0, 0), DxfPoint(3.5, 2)),
      const DxfPolyline([
        DxfPoint(0, 0),
        DxfPoint(2, 0),
        DxfPoint(2, 1),
        DxfPoint(0, 1),
      ], closed: true),
      const DxfCircle(DxfPoint(1, 2), 0.5),
      const DxfText(DxfPoint(0, 0), 'BEAM', 0.2),
    ]);

    expect(dxf, contains('2\nENTITIES\n'));
    expect(dxf, contains('0\nLINE\n'));
    expect(dxf, contains('0\nLWPOLYLINE\n'));
    expect(dxf, contains('0\nCIRCLE\n'));
    expect(dxf, contains('0\nTEXT\n'));
    expect(dxf, endsWith('0\nEOF\n'));
    expect(dxf, isNot(contains('[0, LINE')));
  });

  test('rejects invalid coordinates and degenerate entities', () {
    expect(
      () => buildDxf([const DxfCircle(DxfPoint(0, 0), 0)]),
      throwsArgumentError,
    );
    expect(
      () => buildDxf([
        const DxfLine(DxfPoint(double.nan, 0), DxfPoint(1, 1)),
      ]),
      throwsArgumentError,
    );
    expect(
      () => buildDxf([
        const DxfPolyline([DxfPoint(0, 0)], closed: false),
      ]),
      throwsArgumentError,
    );
  });
}
