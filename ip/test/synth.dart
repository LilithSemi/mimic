import 'package:rohd/rohd.dart';

/// ROHD 0.7 removed `Module.generateSynth`. The tests read the whole
/// SystemVerilog of a module as one string, so this gives it back.
extension MimicSynth on Module {
  String generateSynth() => SynthBuilder(
    this,
    SystemVerilogSynthesizer(),
  ).getSynthFileContents().map((file) => file.contents).join('\n\n');
}
