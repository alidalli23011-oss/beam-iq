import 'dart:math' as math;

enum BeamSupportKind { pin, roller, fixed }

class BeamSupport {
  const BeamSupport({
    required this.position,
    required this.kind,
    required this.name,
  });

  final double position;
  final BeamSupportKind kind;
  final String name;
}

class BeamPointLoad {
  const BeamPointLoad({required this.position, required this.magnitude});

  final double position;
  final double magnitude;
}

class BeamDistributedLoad {
  const BeamDistributedLoad({
    required this.start,
    required this.end,
    required this.magnitude,
  });

  final double start;
  final double end;
  final double magnitude;
}

class BeamAppliedMoment {
  const BeamAppliedMoment({required this.position, required this.magnitude});

  final double position;
  final double magnitude;
}

class BeamStiffnessInput {
  const BeamStiffnessInput({
    required this.length,
    required this.elasticModulusGpa,
    required this.inertiaCm4,
    required this.supports,
    this.pointLoads = const [],
    this.distributedLoads = const [],
    this.moments = const [],
    this.subdivisionsPerSegment = 12,
  });

  final double length;
  final double elasticModulusGpa;
  final double inertiaCm4;
  final List<BeamSupport> supports;
  final List<BeamPointLoad> pointLoads;
  final List<BeamDistributedLoad> distributedLoads;
  final List<BeamAppliedMoment> moments;
  final int subdivisionsPerSegment;
}

class BeamReaction {
  const BeamReaction({
    required this.name,
    required this.position,
    required this.verticalKn,
    required this.momentKnM,
  });

  final String name;
  final double position;
  final double verticalKn;
  final double momentKnM;
}

class BeamResponse {
  const BeamResponse({
    required this.position,
    required this.shearKn,
    required this.momentKnM,
    required this.deflectionMm,
  });

  final double position;
  final double shearKn;
  final double momentKnM;
  final double deflectionMm;
}

class BeamStiffnessResult {
  const BeamStiffnessResult({
    required this.reactions,
    required this.responses,
    required this.maxDeflectionMm,
    required this.maxDeflectionPosition,
    required this.contraflexurePoints,
    required this.equilibriumResidualKn,
    required this.nodes,
  });

  final List<BeamReaction> reactions;
  final List<BeamResponse> responses;
  final double maxDeflectionMm;
  final double maxDeflectionPosition;
  final List<double> contraflexurePoints;
  final double equilibriumResidualKn;
  final List<double> nodes;

  BeamResponse responseAt(double position) {
    if (responses.isEmpty) {
      throw StateError('The analysis result contains no response samples.');
    }
    final x = position
        .clamp(responses.first.position, responses.last.position)
        .toDouble();
    var low = 0;
    var high = responses.length - 1;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (responses[mid].position < x) {
        low = mid + 1;
      } else {
        high = mid;
      }
    }
    if ((responses[low].position - x).abs() <= 1e-12) {
      while (low + 1 < responses.length &&
          (responses[low + 1].position - x).abs() <= 1e-12) {
        low++;
      }
      return responses[low];
    }
    if (low == 0) return responses.first;
    final left = responses[low - 1];
    final right = responses[low];
    final fraction = (x - left.position) / (right.position - left.position);
    return BeamResponse(
      position: x,
      shearKn: left.shearKn + fraction * (right.shearKn - left.shearKn),
      momentKnM: left.momentKnM + fraction * (right.momentKnM - left.momentKnM),
      deflectionMm:
          left.deflectionMm +
          fraction * (right.deflectionMm - left.deflectionMm),
    );
  }
}

class BeamStiffnessEngine {
  const BeamStiffnessEngine();

  BeamStiffnessResult solve(BeamStiffnessInput input) {
    _validate(input);
    final xNodes = _makeNodes(input);
    final nodeCount = xNodes.length;
    final dofCount = nodeCount * 2;
    final stiffness = List.generate(
      dofCount,
      (_) => List<double>.filled(dofCount, 0),
    );
    final force = List<double>.filled(dofCount, 0);
    final ei = input.elasticModulusGpa * 1e9 * input.inertiaCm4 * 1e-8;

    for (var element = 0; element < nodeCount - 1; element++) {
      final x1 = xNodes[element];
      final x2 = xNodes[element + 1];
      final length = x2 - x1;
      final local = _elementStiffness(ei, length);
      final firstDof = element * 2;
      for (var row = 0; row < 4; row++) {
        for (var column = 0; column < 4; column++) {
          stiffness[firstDof + row][firstDof + column] += local[row][column];
        }
      }
      final uniformLoad = input.distributedLoads
          .where(
            (load) => (x1 + x2) / 2 >= load.start && (x1 + x2) / 2 <= load.end,
          )
          .fold<double>(0, (sum, load) => sum + load.magnitude);
      if (uniformLoad != 0) {
        final q = -uniformLoad * 1000;
        final equivalent = [
          q * length / 2,
          q * length * length / 12,
          q * length / 2,
          -q * length * length / 12,
        ];
        for (var i = 0; i < 4; i++) {
          force[firstDof + i] += equivalent[i];
        }
      }
    }

    for (final load in input.pointLoads) {
      final node = _nodeAt(xNodes, load.position);
      force[node * 2] -= load.magnitude * 1000;
    }
    for (final moment in input.moments) {
      final node = _nodeAt(xNodes, moment.position);
      force[node * 2 + 1] += moment.magnitude * 1000;
    }

    final fixedDofs = <int>{};
    for (final support in input.supports) {
      final node = _nodeAt(xNodes, support.position);
      fixedDofs.add(node * 2);
      if (support.kind == BeamSupportKind.fixed) {
        fixedDofs.add(node * 2 + 1);
      }
    }
    final freeDofs = [
      for (var dof = 0; dof < dofCount; dof++)
        if (!fixedDofs.contains(dof)) dof,
    ];
    final reduced = [
      for (final row in freeDofs)
        [for (final column in freeDofs) stiffness[row][column]],
    ];
    final reducedForce = [for (final dof in freeDofs) force[dof]];
    final freeDisplacements = _solveLinearSystem(reduced, reducedForce);
    final displacement = List<double>.filled(dofCount, 0);
    for (var index = 0; index < freeDofs.length; index++) {
      displacement[freeDofs[index]] = freeDisplacements[index];
    }

    final residual = List<double>.filled(dofCount, 0);
    for (var row = 0; row < dofCount; row++) {
      var value = -force[row];
      for (var column = 0; column < dofCount; column++) {
        value += stiffness[row][column] * displacement[column];
      }
      residual[row] = value;
    }
    final reactions = input.supports
        .map((support) {
          final node = _nodeAt(xNodes, support.position);
          return BeamReaction(
            name: support.name,
            position: support.position,
            verticalKn: residual[node * 2] / 1000,
            momentKnM: support.kind == BeamSupportKind.fixed
                ? residual[node * 2 + 1] / 1000
                : 0,
          );
        })
        .toList(growable: false);

    BeamResponse responseAt(double x) {
      final element = _elementAt(xNodes, x);
      final x1 = xNodes[element];
      final x2 = xNodes[element + 1];
      final length = x2 - x1;
      final r = ((x - x1) / length).clamp(0, 1).toDouble();
      final vertical1 = displacement[element * 2];
      final rotation1 = displacement[element * 2 + 1];
      final vertical2 = displacement[element * 2 + 2];
      final rotation2 = displacement[element * 2 + 3];
      final r2 = r * r;
      final r3 = r2 * r;
      final n1 = 1 - 3 * r2 + 2 * r3;
      final n2 = length * (r - 2 * r2 + r3);
      final n3 = 3 * r2 - 2 * r3;
      final n4 = length * (-r2 + r3);
      final deflectionM =
          n1 * vertical1 + n2 * rotation1 + n3 * vertical2 + n4 * rotation2;
      var shearN = 0.0;
      var momentNm = 0.0;
      for (final reaction in reactions) {
        if (reaction.position <= x + 1e-9) {
          shearN += reaction.verticalKn * 1000;
          momentNm += reaction.verticalKn * 1000 * (x - reaction.position);
          momentNm -= reaction.momentKnM * 1000;
        }
      }
      for (final load in input.pointLoads) {
        if (load.position <= x + 1e-9) {
          shearN -= load.magnitude * 1000;
          momentNm -= load.magnitude * 1000 * (x - load.position);
        }
      }
      for (final load in input.distributedLoads) {
        final loadedLength = (x - load.start)
            .clamp(0, load.end - load.start)
            .toDouble();
        if (loadedLength > 0) {
          shearN -= load.magnitude * 1000 * loadedLength;
          momentNm -=
              load.magnitude *
              1000 *
              loadedLength *
              ((x - load.start) - loadedLength / 2);
        }
      }
      for (final applied in input.moments) {
        if (applied.position <= x + 1e-9) {
          momentNm -= applied.magnitude * 1000;
        }
      }
      return BeamResponse(
        position: x,
        shearKn: shearN / 1000,
        momentKnM: momentNm / 1000,
        deflectionMm: deflectionM * 1000,
      );
    }

    final samples = <BeamResponse>[];
    for (var element = 0; element < nodeCount - 1; element++) {
      final start = xNodes[element];
      final end = xNodes[element + 1];
      final discontinuityAtStart =
          element > 0 &&
          (input.pointLoads.any(
                (load) => (load.position - start).abs() < 1e-9,
              ) ||
              input.moments.any(
                (moment) => (moment.position - start).abs() < 1e-9,
              ) ||
              reactions.any(
                (reaction) => (reaction.position - start).abs() < 1e-9,
              ));
      if (discontinuityAtStart) {
        samples.add(responseAt(start - input.length * 1e-7));
        samples.add(responseAt(start));
      }
      for (var sample = 0; sample < 4; sample++) {
        samples.add(responseAt(start + (end - start) * sample / 4));
      }
    }
    samples.add(responseAt(input.length));
    var maxDeflection = samples.first;
    for (final sample in samples.skip(1)) {
      if (sample.deflectionMm.abs() > maxDeflection.deflectionMm.abs()) {
        maxDeflection = sample;
      }
    }
    final contraflexure = <double>[];
    for (var index = 1; index < samples.length; index++) {
      final before = samples[index - 1];
      final after = samples[index];
      if ((after.position - before.position).abs() > input.length * 2e-7 &&
          before.momentKnM * after.momentKnM < 0) {
        final fraction =
            before.momentKnM.abs() /
            (before.momentKnM.abs() + after.momentKnM.abs());
        contraflexure.add(
          before.position + fraction * (after.position - before.position),
        );
      }
    }
    final totalApplied =
        input.pointLoads.fold<double>(0, (sum, load) => sum + load.magnitude) +
        input.distributedLoads.fold<double>(
          0,
          (sum, load) => sum + load.magnitude * (load.end - load.start),
        );
    final totalReaction = reactions.fold<double>(
      0,
      (sum, reaction) => sum + reaction.verticalKn,
    );

    return BeamStiffnessResult(
      reactions: reactions,
      responses: samples,
      maxDeflectionMm: maxDeflection.deflectionMm,
      maxDeflectionPosition: maxDeflection.position,
      contraflexurePoints: contraflexure,
      equilibriumResidualKn: totalReaction - totalApplied,
      nodes: xNodes,
    );
  }

  void _validate(BeamStiffnessInput input) {
    if (!input.length.isFinite || input.length <= 0) {
      throw ArgumentError.value(input.length, 'length', 'Must be positive.');
    }
    if (!input.elasticModulusGpa.isFinite || input.elasticModulusGpa <= 0) {
      throw ArgumentError.value(
        input.elasticModulusGpa,
        'elasticModulusGpa',
        'Must be positive.',
      );
    }
    if (!input.inertiaCm4.isFinite || input.inertiaCm4 <= 0) {
      throw ArgumentError.value(
        input.inertiaCm4,
        'inertiaCm4',
        'Must be positive.',
      );
    }
    if (input.supports.isEmpty) {
      throw ArgumentError('At least one support is required.');
    }
    final restrainedPositions = input.supports
        .map((support) => support.position)
        .toSet();
    if (!input.supports.any(
          (support) => support.kind == BeamSupportKind.fixed,
        ) &&
        restrainedPositions.length < 2) {
      throw StateError(
        'The support configuration permits rigid-body rotation.',
      );
    }
    for (final support in input.supports) {
      _validatePosition(support.position, input.length, 'support position');
    }
    for (final load in input.pointLoads) {
      _validateMagnitude(load.magnitude, 'point load');
      _validatePosition(load.position, input.length, 'point-load position');
    }
    for (final load in input.distributedLoads) {
      _validateMagnitude(load.magnitude, 'distributed load');
      _validatePosition(load.start, input.length, 'distributed-load start');
      _validatePosition(load.end, input.length, 'distributed-load end');
      if (load.start >= load.end) {
        throw ArgumentError('Distributed-load start must precede its end.');
      }
    }
    for (final moment in input.moments) {
      if (!moment.magnitude.isFinite) {
        throw ArgumentError.value(moment.magnitude, 'moment');
      }
      _validatePosition(moment.position, input.length, 'moment position');
    }
  }

  void _validateMagnitude(double magnitude, String name) {
    if (!magnitude.isFinite || magnitude < 0) {
      throw ArgumentError.value(magnitude, name, 'Must be non-negative.');
    }
  }

  void _validatePosition(double position, double length, String name) {
    if (!position.isFinite || position < 0 || position > length) {
      throw ArgumentError.value(position, name, 'Must lie on the beam.');
    }
  }

  List<double> _makeNodes(BeamStiffnessInput input) {
    final breakpoints = <double>[
      0,
      input.length,
      for (final support in input.supports) support.position,
      for (final load in input.pointLoads) load.position,
      for (final load in input.distributedLoads) ...[load.start, load.end],
      for (final moment in input.moments) moment.position,
    ]..sort();
    final unique = <double>[];
    for (final point in breakpoints) {
      if (unique.isEmpty || (point - unique.last).abs() > 1e-9) {
        unique.add(point);
      }
    }
    final subdivisions = input.subdivisionsPerSegment.clamp(1, 40);
    final nodes = <double>[unique.first];
    for (var segment = 0; segment < unique.length - 1; segment++) {
      final start = unique[segment];
      final end = unique[segment + 1];
      for (var part = 1; part <= subdivisions; part++) {
        nodes.add(start + (end - start) * part / subdivisions);
      }
    }
    return nodes;
  }

  int _nodeAt(List<double> nodes, double position) {
    var low = 0;
    var high = nodes.length - 1;
    while (low <= high) {
      final mid = (low + high) ~/ 2;
      if ((nodes[mid] - position).abs() < 1e-8) return mid;
      if (nodes[mid] < position) {
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    throw StateError('No analysis node exists at x=$position.');
  }

  int _elementAt(List<double> nodes, double position) {
    var low = 0;
    var high = nodes.length - 2;
    while (low < high) {
      final mid = (low + high + 1) ~/ 2;
      if (nodes[mid] <= position) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low.clamp(0, nodes.length - 2);
  }

  List<List<double>> _elementStiffness(double ei, double length) {
    final factor = ei / math.pow(length, 3);
    return [
      [12 * factor, 6 * length * factor, -12 * factor, 6 * length * factor],
      [
        6 * length * factor,
        4 * length * length * factor,
        -6 * length * factor,
        2 * length * length * factor,
      ],
      [-12 * factor, -6 * length * factor, 12 * factor, -6 * length * factor],
      [
        6 * length * factor,
        2 * length * length * factor,
        -6 * length * factor,
        4 * length * length * factor,
      ],
    ];
  }

  List<double> _solveLinearSystem(List<List<double>> matrix, List<double> rhs) {
    final size = rhs.length;
    if (size == 0) {
      throw StateError('The beam has no unconstrained degrees of freedom.');
    }
    final a = [
      for (var row = 0; row < size; row++) [...matrix[row], rhs[row]],
    ];
    for (var column = 0; column < size; column++) {
      var pivot = column;
      for (var row = column + 1; row < size; row++) {
        if (a[row][column].abs() > a[pivot][column].abs()) pivot = row;
      }
      if (a[pivot][column].abs() < 1e-12 || !a[pivot][column].isFinite) {
        throw StateError('The support configuration is unstable or singular.');
      }
      if (pivot != column) {
        final swap = a[column];
        a[column] = a[pivot];
        a[pivot] = swap;
      }
      final divisor = a[column][column];
      for (var entry = column; entry <= size; entry++) {
        a[column][entry] /= divisor;
      }
      for (var row = 0; row < size; row++) {
        if (row == column) continue;
        final factor = a[row][column];
        if (factor == 0) continue;
        for (var entry = column; entry <= size; entry++) {
          a[row][entry] -= factor * a[column][entry];
        }
      }
    }
    return [for (var row = 0; row < size; row++) a[row][size]];
  }
}
