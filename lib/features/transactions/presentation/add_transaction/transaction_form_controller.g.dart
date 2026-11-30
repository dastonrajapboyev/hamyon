// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_form_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TransactionForm)
final transactionFormProvider = TransactionFormFamily._();

final class TransactionFormProvider
    extends $NotifierProvider<TransactionForm, TransactionDraft> {
  TransactionFormProvider._({
    required TransactionFormFamily super.from,
    required ({TransactionType initialType, Transaction? editing})
    super.argument,
  }) : super(
         retry: null,
         name: r'transactionFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$transactionFormHash();

  @override
  String toString() {
    return r'transactionFormProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  TransactionForm create() => TransactionForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TransactionDraft value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TransactionDraft>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionFormProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$transactionFormHash() => r'5a0e8b792949d9832c2221ef0b6cbae2441522a7';

final class TransactionFormFamily extends $Family
    with
        $ClassFamilyOverride<
          TransactionForm,
          TransactionDraft,
          TransactionDraft,
          TransactionDraft,
          ({TransactionType initialType, Transaction? editing})
        > {
  TransactionFormFamily._()
    : super(
        retry: null,
        name: r'transactionFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  TransactionFormProvider call({
    required TransactionType initialType,
    Transaction? editing,
  }) => TransactionFormProvider._(
    argument: (initialType: initialType, editing: editing),
    from: this,
  );

  @override
  String toString() => r'transactionFormProvider';
}

abstract class _$TransactionForm extends $Notifier<TransactionDraft> {
  late final _$args =
      ref.$arg as ({TransactionType initialType, Transaction? editing});
  TransactionType get initialType => _$args.initialType;
  Transaction? get editing => _$args.editing;

  TransactionDraft build({
    required TransactionType initialType,
    Transaction? editing,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TransactionDraft, TransactionDraft>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TransactionDraft, TransactionDraft>,
              TransactionDraft,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(initialType: _$args.initialType, editing: _$args.editing),
    );
  }
}
