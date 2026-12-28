class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class StorageException extends AppException {
  const StorageException(super.message);
}

class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class DuplicateEntryException extends AppException {
  const DuplicateEntryException(super.message);
}

class InsufficientStockException extends AppException {
  const InsufficientStockException(super.message);
}
