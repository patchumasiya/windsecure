import 'package:equatable/equatable.dart';

class SignatureRule extends Equatable {
  final String relativePath;
  final bool isDirectory;
  final String? sha256;
  final bool required;

  const SignatureRule({
    required this.relativePath,
    required this.isDirectory,
    this.sha256,
    required this.required,
  });

  SignatureRule copyWith({
    String? relativePath,
    bool? isDirectory,
    String? sha256,
    bool? required,
  }) {
    return SignatureRule(
      relativePath: relativePath ?? this.relativePath,
      isDirectory: isDirectory ?? this.isDirectory,
      sha256: sha256 ?? this.sha256,
      required: required ?? this.required,
    );
  }

  @override
  List<Object?> get props => [
        relativePath,
        isDirectory,
        sha256,
        required,
      ];
}