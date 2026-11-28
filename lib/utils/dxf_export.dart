import 'download_stub.dart'
    if (dart.library.html) 'download_web.dart'
    as platform;

sealed class DxfEntity {
  const DxfEntity();

  String toDxf();
}

class DxfLine extends DxfEntity {
  const DxfLine(this.start, this.end, {this.layer = '0'});

  final DxfPoint start;
  final DxfPoint end;
  final String layer;

  @override
  String toDxf() => _pairs([
    '0',
    'LINE',
    '8',
    layer,
    '10',
    _number(start.x),
    '20',
    _number(start.y),
    '30',
    '0',
    '11',
    _number(end.x),
    '21',
    _number(end.y),
    '31',
    '0',
  ]);
}

class DxfPolyline extends DxfEntity {
  const DxfPolyline(this.points, {this.closed = false, this.layer = '0'});

  final List<DxfPoint> points;
  final bool closed;
  final String layer;

  @override
  String toDxf() => _pairs([
    '0',
    'LWPOLYLINE',
    '8',
    layer,
    '90',
    '${points.length}',
    '70',
    closed ? '1' : '0',
    for (final point in points) ...[
      '10',
      _number(point.x),
      '20',
      _number(point.y),
    ],
  ]);
}

class DxfCircle extends DxfEntity {
  const DxfCircle(this.center, this.radius, {this.layer = '0'});

  final DxfPoint center;
  final double radius;
  final String layer;

  @override
  String toDxf() => _pairs([
    '0',
    'CIRCLE',
    '8',
    layer,
    '10',
    _number(center.x),
    '20',
    _number(center.y),
    '30',
    '0',
    '40',
    _number(radius),
  ]);
}

class DxfText extends DxfEntity {
  const DxfText(this.position, this.value, this.height, {this.layer = '0'});

  final DxfPoint position;
  final String value;
  final double height;
  final String layer;

  @override
  String toDxf() => _pairs([
    '0',
    'TEXT',
    '8',
    layer,
    '10',
    _number(position.x),
    '20',
    _number(position.y),
    '30',
    '0',
    '40',
    _number(height),
    '1',
    _escapeText(value),
  ]);
}

class DxfPoint {
  const DxfPoint(this.x, this.y);

  final double x;
  final double y;
}

String buildDxf(List<DxfEntity> entities) {
  if (entities.any((entity) {
    if (entity case DxfLine(:final start, :final end)) {
      return !_validPoint(start) || !_validPoint(end);
    }
    if (entity case DxfPolyline(:final points)) {
      return points.length < 2 || points.any((point) => !_validPoint(point));
    }
    if (entity case DxfCircle(:final center, :final radius)) {
      return !_validPoint(center) || !radius.isFinite || radius <= 0;
    }
    if (entity case DxfText(:final position, :final height)) {
      return !_validPoint(position) || !height.isFinite || height <= 0;
    }
    return true;
  })) {
    throw ArgumentError('DXF entities must contain finite valid geometry.');
  }

  return [
    '0',
    'SECTION',
    '2',
    'HEADER',
    '9',
    r'$ACADVER',
    '1',
    'AC1015',
    '0',
    'ENDSEC',
    '0',
    'SECTION',
    '2',
    'ENTITIES',
    for (final entity in entities)
      ...entity.toDxf().trimRight().split('\n'),
    '0',
    'ENDSEC',
    '0',
    'EOF',
    '',
  ].join('\n');
}

Future<void> downloadDxf(
  List<DxfEntity> entities, {
  String filename = 'beam_cad_drawing.dxf',
}) => platform.downloadTextFile(
  filename,
  buildDxf(entities),
  'application/dxf;charset=utf-8',
);

String _pairs(List<String> values) {
  final output = <String>[];
  for (var index = 0; index < values.length; index += 2) {
    output
      ..add(values[index])
      ..add(values[index + 1]);
  }
  return output.join('\n');
}

bool _validPoint(DxfPoint point) => point.x.isFinite && point.y.isFinite;

String _number(double value) =>
    value.toStringAsFixed(6).replaceFirst(RegExp(r'\.?0+$'), '');

String _escapeText(String value) =>
    value.replaceAll('\\', '\\\\').replaceAll('\r', ' ').replaceAll('\n', ' ');
