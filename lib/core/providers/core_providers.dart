// =============================================================================
// core_providers.dart - ILOVA BO'YLAB UMUMIY "XIZMATLAR"
// =============================================================================
// Riverpod provider - "qiymatni qanday yaratishni biladigan retsept".
// Kerakli joyda `ref.watch(xProvider)` deb olinadi, Riverpod uni bir marta
// yaratadi va keshlaydi.
//
// React bilan solishtirish:
//   React Context:   <ClockContext.Provider value={Date.now}>  +  useContext
//   Riverpod:        @riverpod Clock clock(Ref ref) => ...     +  ref.watch
// Farqi: provider'lar GLOBAL e'lon qilinadi (komponent daraxtiga
// bog'liq emas), qiymat esa `ProviderScope` ichida yashaydi va testda
// osongina almashtiriladi (override).
// =============================================================================

import 'package:hamyon/core/domain/clock.dart';
import 'package:hamyon/core/domain/id_generator.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'core_providers.g.dart';

// `@Riverpod(keepAlive: true)` - hech kim ishlatmasa ham provider
// xotirada qoladi. Default (`@riverpod`) provider'lar "autoDispose":
// oxirgi tinglovchi ketganda o'chiriladi (React Query'dagi gcTime kabi).

/// Hozirgi vaqt manbai. Testda `clockProvider.overrideWithValue(...)`.
@Riverpod(keepAlive: true)
Clock clock(Ref ref) => DateTime.now;

/// Yangi yozuvlar uchun ID generatori (UUID v7).
@Riverpod(keepAlive: true)
IdGenerator idGenerator(Ref ref) => const UuidV7IdGenerator();
