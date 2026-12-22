import 'package:equatable/equatable.dart';

import '../../domain/entities/signature_rule.dart';

class SignatureRuleModel extends Equatable {
  final String relativePath;
  final bool isDirectory;
  final String? sha256;
  final bool required;

  const SignatureRuleModel({
    required this.relativePath,
    required this.isDirectory,
    this.sha256,
    required this.required,
  });

  factory SignatureRuleModel.fromJson(Map<String, dynamic> json) {
    final rawPath = json['relative_path'];
    if (rawPath is! String || rawPath.isEmpty) {
      throw const FormatException('Champ relative_path manquant ou invalide');
    }

    return SignatureRuleModel(
      relativePath: rawPath,
      isDirectory: json['is_directory'] as bool? ?? false,
      sha256: json['sha256'] as String?,
      required: json['required'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'relative_path': relativePath,
      'is_directory': isDirectory,
      'sha256': sha256,
      'required': required,
    };
  }

  factory SignatureRuleModel.fromEntity(SignatureRule entity) {
    return SignatureRuleModel(
      relativePath: entity.relativePath,
      isDirectory: entity.isDirectory,
      sha256: entity.sha256,
      required: entity.required,
    );
  }

  SignatureRule toEntity() {
    return SignatureRule(
      relativePath: relativePath,
      isDirectory: isDirectory,
      sha256: sha256,
      required: required,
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