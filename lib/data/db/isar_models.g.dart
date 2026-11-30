// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'isar_models.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetFlashcardRecordCollection on Isar {
  IsarCollection<FlashcardRecord> get flashcards => this.collection();
}

const FlashcardRecordSchema = CollectionSchema(
  name: r'Flashcard',
  id: -5712857134961670327,
  properties: {
    r'audioMode': PropertySchema(
      id: 0,
      name: r'audioMode',
      type: IsarType.string,
      enumMap: _FlashcardRecordaudioModeEnumValueMap,
    ),
    r'audioPath': PropertySchema(id: 1, name: r'audioPath', type: IsarType.string),
    r'cardId': PropertySchema(id: 2, name: r'cardId', type: IsarType.long),
    r'category': PropertySchema(id: 3, name: r'category', type: IsarType.string),
    r'difficulty': PropertySchema(id: 4, name: r'difficulty', type: IsarType.long),
    r'due': PropertySchema(id: 5, name: r'due', type: IsarType.dateTime),
    r'examplesJson': PropertySchema(id: 6, name: r'examplesJson', type: IsarType.string),
    r'freqRank': PropertySchema(id: 7, name: r'freqRank', type: IsarType.long),
    r'front': PropertySchema(id: 8, name: r'front', type: IsarType.string),
    r'key': PropertySchema(id: 9, name: r'key', type: IsarType.string),
    r'lapses': PropertySchema(id: 10, name: r'lapses', type: IsarType.long),
    r'lastReview': PropertySchema(id: 11, name: r'lastReview', type: IsarType.dateTime),
    r'meaningsJson': PropertySchema(id: 12, name: r'meaningsJson', type: IsarType.string),
    r'note': PropertySchema(id: 13, name: r'note', type: IsarType.string),
    r'packId': PropertySchema(id: 14, name: r'packId', type: IsarType.string),
    r'phase': PropertySchema(id: 15, name: r'phase', type: IsarType.string, enumMap: _FlashcardRecordphaseEnumValueMap),
    r'reps': PropertySchema(id: 16, name: r'reps', type: IsarType.long),
    r'roman': PropertySchema(id: 17, name: r'roman', type: IsarType.string),
    r'silentVariant': PropertySchema(id: 18, name: r'silentVariant', type: IsarType.string),
    r'srsDifficulty': PropertySchema(id: 19, name: r'srsDifficulty', type: IsarType.double),
    r'stability': PropertySchema(id: 20, name: r'stability', type: IsarType.double),
    r'tags': PropertySchema(id: 21, name: r'tags', type: IsarType.stringList),
  },

  estimateSize: _flashcardRecordEstimateSize,
  serialize: _flashcardRecordSerialize,
  deserialize: _flashcardRecordDeserialize,
  deserializeProp: _flashcardRecordDeserializeProp,
  idName: r'isarId',
  indexes: {
    r'packId_cardId': IndexSchema(
      id: -1715339270538775329,
      name: r'packId_cardId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(name: r'packId', type: IndexType.hash, caseSensitive: true),
        IndexPropertySchema(name: r'cardId', type: IndexType.value, caseSensitive: false),
      ],
    ),
    r'category': IndexSchema(
      id: -7560358558326323820,
      name: r'category',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'category', type: IndexType.hash, caseSensitive: true)],
    ),
    r'tags': IndexSchema(
      id: 4029205728550669204,
      name: r'tags',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'tags', type: IndexType.value, caseSensitive: true)],
    ),
    r'due': IndexSchema(
      id: -3213713132632231126,
      name: r'due',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'due', type: IndexType.value, caseSensitive: false)],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _flashcardRecordGetId,
  getLinks: _flashcardRecordGetLinks,
  attach: _flashcardRecordAttach,
  version: '3.4.1',
);

int _flashcardRecordEstimateSize(FlashcardRecord object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.audioMode.name.length * 3;
  {
    final value = object.audioPath;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.category.length * 3;
  bytesCount += 3 + object.examplesJson.length * 3;
  bytesCount += 3 + object.front.length * 3;
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.meaningsJson.length * 3;
  bytesCount += 3 + object.note.length * 3;
  bytesCount += 3 + object.packId.length * 3;
  bytesCount += 3 + object.phase.name.length * 3;
  bytesCount += 3 + object.roman.length * 3;
  {
    final value = object.silentVariant;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.tags.length * 3;
  {
    for (var i = 0; i < object.tags.length; i++) {
      final value = object.tags[i];
      bytesCount += value.length * 3;
    }
  }
  return bytesCount;
}

void _flashcardRecordSerialize(
  FlashcardRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.audioMode.name);
  writer.writeString(offsets[1], object.audioPath);
  writer.writeLong(offsets[2], object.cardId);
  writer.writeString(offsets[3], object.category);
  writer.writeLong(offsets[4], object.difficulty);
  writer.writeDateTime(offsets[5], object.due);
  writer.writeString(offsets[6], object.examplesJson);
  writer.writeLong(offsets[7], object.freqRank);
  writer.writeString(offsets[8], object.front);
  writer.writeString(offsets[9], object.key);
  writer.writeLong(offsets[10], object.lapses);
  writer.writeDateTime(offsets[11], object.lastReview);
  writer.writeString(offsets[12], object.meaningsJson);
  writer.writeString(offsets[13], object.note);
  writer.writeString(offsets[14], object.packId);
  writer.writeString(offsets[15], object.phase.name);
  writer.writeLong(offsets[16], object.reps);
  writer.writeString(offsets[17], object.roman);
  writer.writeString(offsets[18], object.silentVariant);
  writer.writeDouble(offsets[19], object.srsDifficulty);
  writer.writeDouble(offsets[20], object.stability);
  writer.writeStringList(offsets[21], object.tags);
}

FlashcardRecord _flashcardRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = FlashcardRecord();
  object.audioMode = _FlashcardRecordaudioModeValueEnumMap[reader.readStringOrNull(offsets[0])] ?? AudioMode.needs;
  object.audioPath = reader.readStringOrNull(offsets[1]);
  object.cardId = reader.readLong(offsets[2]);
  object.category = reader.readString(offsets[3]);
  object.difficulty = reader.readLong(offsets[4]);
  object.due = reader.readDateTimeOrNull(offsets[5]);
  object.examplesJson = reader.readString(offsets[6]);
  object.freqRank = reader.readLong(offsets[7]);
  object.front = reader.readString(offsets[8]);
  object.key = reader.readString(offsets[9]);
  object.lapses = reader.readLong(offsets[10]);
  object.lastReview = reader.readDateTimeOrNull(offsets[11]);
  object.meaningsJson = reader.readString(offsets[12]);
  object.note = reader.readString(offsets[13]);
  object.packId = reader.readString(offsets[14]);
  object.phase = _FlashcardRecordphaseValueEnumMap[reader.readStringOrNull(offsets[15])] ?? CardPhase.fresh;
  object.reps = reader.readLong(offsets[16]);
  object.roman = reader.readString(offsets[17]);
  object.silentVariant = reader.readStringOrNull(offsets[18]);
  object.srsDifficulty = reader.readDouble(offsets[19]);
  object.stability = reader.readDouble(offsets[20]);
  object.tags = reader.readStringList(offsets[21]) ?? [];
  return object;
}

P _flashcardRecordDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0:
      return (_FlashcardRecordaudioModeValueEnumMap[reader.readStringOrNull(offset)] ?? AudioMode.needs) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readLong(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readString(offset)) as P;
    case 10:
      return (reader.readLong(offset)) as P;
    case 11:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 12:
      return (reader.readString(offset)) as P;
    case 13:
      return (reader.readString(offset)) as P;
    case 14:
      return (reader.readString(offset)) as P;
    case 15:
      return (_FlashcardRecordphaseValueEnumMap[reader.readStringOrNull(offset)] ?? CardPhase.fresh) as P;
    case 16:
      return (reader.readLong(offset)) as P;
    case 17:
      return (reader.readString(offset)) as P;
    case 18:
      return (reader.readStringOrNull(offset)) as P;
    case 19:
      return (reader.readDouble(offset)) as P;
    case 20:
      return (reader.readDouble(offset)) as P;
    case 21:
      return (reader.readStringList(offset) ?? []) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _FlashcardRecordaudioModeEnumValueMap = {r'needs': r'needs', r'enhances': r'enhances', r'ignores': r'ignores'};
const _FlashcardRecordaudioModeValueEnumMap = {
  r'needs': AudioMode.needs,
  r'enhances': AudioMode.enhances,
  r'ignores': AudioMode.ignores,
};
const _FlashcardRecordphaseEnumValueMap = {
  r'fresh': r'fresh',
  r'learning': r'learning',
  r'review': r'review',
  r'relearning': r'relearning',
};
const _FlashcardRecordphaseValueEnumMap = {
  r'fresh': CardPhase.fresh,
  r'learning': CardPhase.learning,
  r'review': CardPhase.review,
  r'relearning': CardPhase.relearning,
};

Id _flashcardRecordGetId(FlashcardRecord object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _flashcardRecordGetLinks(FlashcardRecord object) {
  return [];
}

void _flashcardRecordAttach(IsarCollection<dynamic> col, Id id, FlashcardRecord object) {}

extension FlashcardRecordQueryWhereSort on QueryBuilder<FlashcardRecord, FlashcardRecord, QWhere> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhere> anyTagsElement() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'tags'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhere> anyDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'due'));
    });
  }
}

extension FlashcardRecordQueryWhere on QueryBuilder<FlashcardRecord, FlashcardRecord, QWhereClause> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: isarId, upper: isarId));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false))
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false));
      } else {
        return query
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false))
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false));
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> isarIdGreaterThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: include));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: include));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdEqualToAnyCardId(String packId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'packId_cardId', value: [packId]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdNotEqualToAnyCardId(String packId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId_cardId', lower: [], upper: [packId], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId_cardId', lower: [packId], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId_cardId', lower: [packId], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId_cardId', lower: [], upper: [packId], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdCardIdEqualTo(String packId, int cardId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'packId_cardId', value: [packId, cardId]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdEqualToCardIdNotEqualTo(
    String packId,
    int cardId,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'packId_cardId',
                lower: [packId],
                upper: [packId, cardId],
                includeUpper: false,
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'packId_cardId',
                lower: [packId, cardId],
                includeLower: false,
                upper: [packId],
              ),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'packId_cardId',
                lower: [packId, cardId],
                includeLower: false,
                upper: [packId],
              ),
            )
            .addWhereClause(
              IndexWhereClause.between(
                indexName: r'packId_cardId',
                lower: [packId],
                upper: [packId, cardId],
                includeUpper: false,
              ),
            );
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdEqualToCardIdGreaterThan(
    String packId,
    int cardId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'packId_cardId',
          lower: [packId, cardId],
          includeLower: include,
          upper: [packId],
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdEqualToCardIdLessThan(
    String packId,
    int cardId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'packId_cardId',
          lower: [packId],
          upper: [packId, cardId],
          includeUpper: include,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> packIdEqualToCardIdBetween(
    String packId,
    int lowerCardId,
    int upperCardId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'packId_cardId',
          lower: [packId, lowerCardId],
          includeLower: includeLower,
          upper: [packId, upperCardId],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> categoryEqualTo(String category) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'category', value: [category]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> categoryNotEqualTo(String category) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'category', lower: [], upper: [category], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'category', lower: [category], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'category', lower: [category], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'category', lower: [], upper: [category], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementEqualTo(String tagsElement) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'tags', value: [tagsElement]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementNotEqualTo(String tagsElement) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'tags', lower: [], upper: [tagsElement], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'tags', lower: [tagsElement], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'tags', lower: [tagsElement], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'tags', lower: [], upper: [tagsElement], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementGreaterThan(
    String tagsElement, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'tags', lower: [tagsElement], includeLower: include, upper: []),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementLessThan(
    String tagsElement, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'tags', lower: [], upper: [tagsElement], includeUpper: include),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementBetween(
    String lowerTagsElement,
    String upperTagsElement, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'tags',
          lower: [lowerTagsElement],
          includeLower: includeLower,
          upper: [upperTagsElement],
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementStartsWith(String TagsElementPrefix) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'tags',
          lower: [TagsElementPrefix],
          upper: ['$TagsElementPrefix\u{FFFFF}'],
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'tags', value: ['']));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> tagsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.lessThan(indexName: r'tags', upper: ['']))
            .addWhereClause(IndexWhereClause.greaterThan(indexName: r'tags', lower: ['']));
      } else {
        return query
            .addWhereClause(IndexWhereClause.greaterThan(indexName: r'tags', lower: ['']))
            .addWhereClause(IndexWhereClause.lessThan(indexName: r'tags', upper: ['']));
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'due', value: [null]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'due', lower: [null], includeLower: false, upper: []),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueEqualTo(DateTime? due) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'due', value: [due]));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueNotEqualTo(DateTime? due) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(indexName: r'due', lower: [], upper: [due], includeUpper: false))
            .addWhereClause(IndexWhereClause.between(indexName: r'due', lower: [due], includeLower: false, upper: []));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(indexName: r'due', lower: [due], includeLower: false, upper: []))
            .addWhereClause(IndexWhereClause.between(indexName: r'due', lower: [], upper: [due], includeUpper: false));
      }
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueGreaterThan(
    DateTime? due, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'due', lower: [due], includeLower: include, upper: []),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueLessThan(DateTime? due, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'due', lower: [], upper: [due], includeUpper: include),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterWhereClause> dueBetween(
    DateTime? lowerDue,
    DateTime? upperDue, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'due',
          lower: [lowerDue],
          includeLower: includeLower,
          upper: [upperDue],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension FlashcardRecordQueryFilter on QueryBuilder<FlashcardRecord, FlashcardRecord, QFilterCondition> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeEqualTo(
    AudioMode value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'audioMode', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeGreaterThan(
    AudioMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'audioMode',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeLessThan(
    AudioMode value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'audioMode', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeBetween(
    AudioMode lower,
    AudioMode upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'audioMode',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'audioMode', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'audioMode', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'audioMode', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'audioMode', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'audioMode', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioModeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'audioMode', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'audioPath'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'audioPath'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'audioPath', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'audioPath',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'audioPath', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'audioPath',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'audioPath', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'audioPath', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'audioPath', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'audioPath', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'audioPath', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> audioPathIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'audioPath', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> cardIdEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'cardId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> cardIdGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'cardId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> cardIdLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'cardId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> cardIdBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cardId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'category', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'category',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'category', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'category',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'category', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'category', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'category', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'category', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'category', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> categoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'category', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> difficultyEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'difficulty', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> difficultyGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'difficulty', value: value),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> difficultyLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'difficulty', value: value),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> difficultyBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'difficulty',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'due'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'due'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'due', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'due', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'due', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> dueBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'due',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'examplesJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'examplesJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'examplesJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'examplesJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'examplesJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'examplesJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'examplesJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'examplesJson', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'examplesJson', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> examplesJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'examplesJson', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> freqRankEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'freqRank', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> freqRankGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'freqRank', value: value),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> freqRankLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'freqRank', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> freqRankBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'freqRank',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'front',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'front', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'front', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'front', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> frontIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'front', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'isarId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> isarIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> isarIdLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'key', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'key', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'key', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lapsesEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'lapses', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lapsesGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'lapses', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lapsesLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'lapses', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lapsesBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lapses',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'lastReview'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'lastReview'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'lastReview', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'lastReview', value: value),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'lastReview', value: value),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> lastReviewBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'lastReview',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'meaningsJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'meaningsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'meaningsJson',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'meaningsJson',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'meaningsJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'meaningsJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'meaningsJson', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'meaningsJson', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'meaningsJson', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> meaningsJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'meaningsJson', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'note',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'note', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'note', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'note', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> noteIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'note', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'packId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'packId', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'packId', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> packIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'packId', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseEqualTo(
    CardPhase value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseGreaterThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseLessThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseBetween(
    CardPhase lower,
    CardPhase upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'phase',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'phase', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'phase', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'phase', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> phaseIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'phase', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> repsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'reps', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> repsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'reps', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> repsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'reps', value: value));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> repsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reps',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'roman',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'roman', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'roman', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'roman', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> romanIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'roman', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'silentVariant'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'silentVariant'));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'silentVariant', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'silentVariant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'silentVariant',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'silentVariant',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'silentVariant', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'silentVariant', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'silentVariant', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'silentVariant', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'silentVariant', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> silentVariantIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'silentVariant', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> srsDifficultyEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'srsDifficulty', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> srsDifficultyGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'srsDifficulty', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> srsDifficultyLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'srsDifficulty', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> srsDifficultyBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'srsDifficulty',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> stabilityEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'stability', value: value, epsilon: epsilon));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> stabilityGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'stability', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> stabilityLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'stability', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> stabilityBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stability',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'tags',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'tags', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'tags', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'tags', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsElementIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'tags', value: ''));
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsLengthEqualTo(int length) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', length, true, length, true);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', 0, true, 0, true);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', 0, false, 999999, true);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsLengthLessThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', 0, true, length, include);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsLengthGreaterThan(
    int length, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', length, include, 999999, true);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterFilterCondition> tagsLengthBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.listLength(r'tags', lower, includeLower, upper, includeUpper);
    });
  }
}

extension FlashcardRecordQueryObject on QueryBuilder<FlashcardRecord, FlashcardRecord, QFilterCondition> {}

extension FlashcardRecordQueryLinks on QueryBuilder<FlashcardRecord, FlashcardRecord, QFilterCondition> {}

extension FlashcardRecordQuerySortBy on QueryBuilder<FlashcardRecord, FlashcardRecord, QSortBy> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByAudioMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioMode', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByAudioModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioMode', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByAudioPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioPath', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByAudioPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioPath', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByCardId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByCardIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByDueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByExamplesJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'examplesJson', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByExamplesJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'examplesJson', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByFreqRank() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'freqRank', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByFreqRankDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'freqRank', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByFront() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'front', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByFrontDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'front', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByLapsesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByLastReview() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastReview', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByLastReviewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastReview', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByMeaningsJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaningsJson', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByMeaningsJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaningsJson', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByPhase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phase', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByPhaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phase', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByReps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reps', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByRepsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reps', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByRoman() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roman', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByRomanDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roman', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortBySilentVariant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'silentVariant', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortBySilentVariantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'silentVariant', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortBySrsDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'srsDifficulty', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortBySrsDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'srsDifficulty', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> sortByStabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.desc);
    });
  }
}

extension FlashcardRecordQuerySortThenBy on QueryBuilder<FlashcardRecord, FlashcardRecord, QSortThenBy> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByAudioMode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioMode', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByAudioModeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioMode', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByAudioPath() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioPath', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByAudioPathDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioPath', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByCardId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByCardIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardId', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficulty', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByDueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'due', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByExamplesJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'examplesJson', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByExamplesJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'examplesJson', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByFreqRank() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'freqRank', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByFreqRankDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'freqRank', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByFront() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'front', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByFrontDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'front', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByLapsesDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lapses', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByLastReview() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastReview', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByLastReviewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastReview', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByMeaningsJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaningsJson', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByMeaningsJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'meaningsJson', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByNote() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByNoteDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'note', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByPhase() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phase', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByPhaseDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phase', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByReps() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reps', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByRepsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reps', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByRoman() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roman', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByRomanDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'roman', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenBySilentVariant() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'silentVariant', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenBySilentVariantDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'silentVariant', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenBySrsDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'srsDifficulty', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenBySrsDifficultyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'srsDifficulty', Sort.desc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.asc);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QAfterSortBy> thenByStabilityDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stability', Sort.desc);
    });
  }
}

extension FlashcardRecordQueryWhereDistinct on QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> {
  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByAudioMode({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioMode', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByAudioPath({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioPath', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByCardId() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardId');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByCategory({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difficulty');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByDue() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'due');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByExamplesJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'examplesJson', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByFreqRank() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'freqRank');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByFront({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'front', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByLapses() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lapses');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByLastReview() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastReview');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByMeaningsJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'meaningsJson', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByNote({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'note', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByPackId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'packId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByPhase({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'phase', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByReps() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reps');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByRoman({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'roman', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctBySilentVariant({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'silentVariant', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctBySrsDifficulty() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'srsDifficulty');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByStability() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stability');
    });
  }

  QueryBuilder<FlashcardRecord, FlashcardRecord, QDistinct> distinctByTags() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'tags');
    });
  }
}

extension FlashcardRecordQueryProperty on QueryBuilder<FlashcardRecord, FlashcardRecord, QQueryProperty> {
  QueryBuilder<FlashcardRecord, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<FlashcardRecord, AudioMode, QQueryOperations> audioModeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioMode');
    });
  }

  QueryBuilder<FlashcardRecord, String?, QQueryOperations> audioPathProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioPath');
    });
  }

  QueryBuilder<FlashcardRecord, int, QQueryOperations> cardIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardId');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<FlashcardRecord, int, QQueryOperations> difficultyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difficulty');
    });
  }

  QueryBuilder<FlashcardRecord, DateTime?, QQueryOperations> dueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'due');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> examplesJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'examplesJson');
    });
  }

  QueryBuilder<FlashcardRecord, int, QQueryOperations> freqRankProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'freqRank');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> frontProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'front');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<FlashcardRecord, int, QQueryOperations> lapsesProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lapses');
    });
  }

  QueryBuilder<FlashcardRecord, DateTime?, QQueryOperations> lastReviewProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastReview');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> meaningsJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'meaningsJson');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> noteProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'note');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> packIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'packId');
    });
  }

  QueryBuilder<FlashcardRecord, CardPhase, QQueryOperations> phaseProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'phase');
    });
  }

  QueryBuilder<FlashcardRecord, int, QQueryOperations> repsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reps');
    });
  }

  QueryBuilder<FlashcardRecord, String, QQueryOperations> romanProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'roman');
    });
  }

  QueryBuilder<FlashcardRecord, String?, QQueryOperations> silentVariantProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'silentVariant');
    });
  }

  QueryBuilder<FlashcardRecord, double, QQueryOperations> srsDifficultyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'srsDifficulty');
    });
  }

  QueryBuilder<FlashcardRecord, double, QQueryOperations> stabilityProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stability');
    });
  }

  QueryBuilder<FlashcardRecord, List<String>, QQueryOperations> tagsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'tags');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetReviewLogRecordCollection on Isar {
  IsarCollection<ReviewLogRecord> get reviewLogs => this.collection();
}

const ReviewLogRecordSchema = CollectionSchema(
  name: r'ReviewLog',
  id: 8076174363960605985,
  properties: {
    r'cardKey': PropertySchema(id: 0, name: r'cardKey', type: IsarType.string),
    r'difficultyAfter': PropertySchema(id: 1, name: r'difficultyAfter', type: IsarType.double),
    r'elapsedDays': PropertySchema(id: 2, name: r'elapsedDays', type: IsarType.double),
    r'packId': PropertySchema(id: 3, name: r'packId', type: IsarType.string),
    r'phaseAfter': PropertySchema(
      id: 4,
      name: r'phaseAfter',
      type: IsarType.string,
      enumMap: _ReviewLogRecordphaseAfterEnumValueMap,
    ),
    r'phaseBefore': PropertySchema(
      id: 5,
      name: r'phaseBefore',
      type: IsarType.string,
      enumMap: _ReviewLogRecordphaseBeforeEnumValueMap,
    ),
    r'rating': PropertySchema(
      id: 6,
      name: r'rating',
      type: IsarType.string,
      enumMap: _ReviewLogRecordratingEnumValueMap,
    ),
    r'reviewedAt': PropertySchema(id: 7, name: r'reviewedAt', type: IsarType.dateTime),
    r'scheduledDays': PropertySchema(id: 8, name: r'scheduledDays', type: IsarType.double),
    r'stabilityAfter': PropertySchema(id: 9, name: r'stabilityAfter', type: IsarType.double),
    r'stabilityBefore': PropertySchema(id: 10, name: r'stabilityBefore', type: IsarType.double),
  },

  estimateSize: _reviewLogRecordEstimateSize,
  serialize: _reviewLogRecordSerialize,
  deserialize: _reviewLogRecordDeserialize,
  deserializeProp: _reviewLogRecordDeserializeProp,
  idName: r'id',
  indexes: {
    r'cardKey': IndexSchema(
      id: 2015851458451759301,
      name: r'cardKey',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'cardKey', type: IndexType.hash, caseSensitive: true)],
    ),
    r'packId': IndexSchema(
      id: 8730215967688696519,
      name: r'packId',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'packId', type: IndexType.hash, caseSensitive: true)],
    ),
    r'reviewedAt': IndexSchema(
      id: 2320441059134539159,
      name: r'reviewedAt',
      unique: false,
      replace: false,
      properties: [IndexPropertySchema(name: r'reviewedAt', type: IndexType.value, caseSensitive: false)],
    ),
  },
  links: {},
  embeddedSchemas: {},

  getId: _reviewLogRecordGetId,
  getLinks: _reviewLogRecordGetLinks,
  attach: _reviewLogRecordAttach,
  version: '3.4.1',
);

int _reviewLogRecordEstimateSize(ReviewLogRecord object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.cardKey.length * 3;
  bytesCount += 3 + object.packId.length * 3;
  bytesCount += 3 + object.phaseAfter.name.length * 3;
  bytesCount += 3 + object.phaseBefore.name.length * 3;
  bytesCount += 3 + object.rating.name.length * 3;
  return bytesCount;
}

void _reviewLogRecordSerialize(
  ReviewLogRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.cardKey);
  writer.writeDouble(offsets[1], object.difficultyAfter);
  writer.writeDouble(offsets[2], object.elapsedDays);
  writer.writeString(offsets[3], object.packId);
  writer.writeString(offsets[4], object.phaseAfter.name);
  writer.writeString(offsets[5], object.phaseBefore.name);
  writer.writeString(offsets[6], object.rating.name);
  writer.writeDateTime(offsets[7], object.reviewedAt);
  writer.writeDouble(offsets[8], object.scheduledDays);
  writer.writeDouble(offsets[9], object.stabilityAfter);
  writer.writeDouble(offsets[10], object.stabilityBefore);
}

ReviewLogRecord _reviewLogRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ReviewLogRecord();
  object.cardKey = reader.readString(offsets[0]);
  object.difficultyAfter = reader.readDouble(offsets[1]);
  object.elapsedDays = reader.readDouble(offsets[2]);
  object.id = id;
  object.packId = reader.readString(offsets[3]);
  object.phaseAfter = _ReviewLogRecordphaseAfterValueEnumMap[reader.readStringOrNull(offsets[4])] ?? CardPhase.fresh;
  object.phaseBefore = _ReviewLogRecordphaseBeforeValueEnumMap[reader.readStringOrNull(offsets[5])] ?? CardPhase.fresh;
  object.rating = _ReviewLogRecordratingValueEnumMap[reader.readStringOrNull(offsets[6])] ?? Rating.again;
  object.reviewedAt = reader.readDateTime(offsets[7]);
  object.scheduledDays = reader.readDouble(offsets[8]);
  object.stabilityAfter = reader.readDouble(offsets[9]);
  object.stabilityBefore = reader.readDouble(offsets[10]);
  return object;
}

P _reviewLogRecordDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDouble(offset)) as P;
    case 2:
      return (reader.readDouble(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (_ReviewLogRecordphaseAfterValueEnumMap[reader.readStringOrNull(offset)] ?? CardPhase.fresh) as P;
    case 5:
      return (_ReviewLogRecordphaseBeforeValueEnumMap[reader.readStringOrNull(offset)] ?? CardPhase.fresh) as P;
    case 6:
      return (_ReviewLogRecordratingValueEnumMap[reader.readStringOrNull(offset)] ?? Rating.again) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    case 8:
      return (reader.readDouble(offset)) as P;
    case 9:
      return (reader.readDouble(offset)) as P;
    case 10:
      return (reader.readDouble(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _ReviewLogRecordphaseAfterEnumValueMap = {
  r'fresh': r'fresh',
  r'learning': r'learning',
  r'review': r'review',
  r'relearning': r'relearning',
};
const _ReviewLogRecordphaseAfterValueEnumMap = {
  r'fresh': CardPhase.fresh,
  r'learning': CardPhase.learning,
  r'review': CardPhase.review,
  r'relearning': CardPhase.relearning,
};
const _ReviewLogRecordphaseBeforeEnumValueMap = {
  r'fresh': r'fresh',
  r'learning': r'learning',
  r'review': r'review',
  r'relearning': r'relearning',
};
const _ReviewLogRecordphaseBeforeValueEnumMap = {
  r'fresh': CardPhase.fresh,
  r'learning': CardPhase.learning,
  r'review': CardPhase.review,
  r'relearning': CardPhase.relearning,
};
const _ReviewLogRecordratingEnumValueMap = {r'again': r'again', r'hard': r'hard', r'good': r'good', r'easy': r'easy'};
const _ReviewLogRecordratingValueEnumMap = {
  r'again': Rating.again,
  r'hard': Rating.hard,
  r'good': Rating.good,
  r'easy': Rating.easy,
};

Id _reviewLogRecordGetId(ReviewLogRecord object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _reviewLogRecordGetLinks(ReviewLogRecord object) {
  return [];
}

void _reviewLogRecordAttach(IsarCollection<dynamic> col, Id id, ReviewLogRecord object) {
  object.id = id;
}

extension ReviewLogRecordQueryWhereSort on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QWhere> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhere> anyReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IndexWhereClause.any(indexName: r'reviewedAt'));
    });
  }
}

extension ReviewLogRecordQueryWhere on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QWhereClause> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: false))
            .addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: false));
      } else {
        return query
            .addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: false))
            .addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: false));
      }
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: id, includeLower: include));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: id, includeUpper: include));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(lower: lowerId, includeLower: includeLower, upper: upperId, includeUpper: includeUpper),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> cardKeyEqualTo(String cardKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'cardKey', value: [cardKey]));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> cardKeyNotEqualTo(String cardKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'cardKey', lower: [], upper: [cardKey], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'cardKey', lower: [cardKey], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'cardKey', lower: [cardKey], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'cardKey', lower: [], upper: [cardKey], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> packIdEqualTo(String packId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'packId', value: [packId]));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> packIdNotEqualTo(String packId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId', lower: [], upper: [packId], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId', lower: [packId], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId', lower: [packId], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'packId', lower: [], upper: [packId], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> reviewedAtEqualTo(DateTime reviewedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(indexName: r'reviewedAt', value: [reviewedAt]));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> reviewedAtNotEqualTo(DateTime reviewedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'reviewedAt', lower: [], upper: [reviewedAt], includeUpper: false),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'reviewedAt', lower: [reviewedAt], includeLower: false, upper: []),
            );
      } else {
        return query
            .addWhereClause(
              IndexWhereClause.between(indexName: r'reviewedAt', lower: [reviewedAt], includeLower: false, upper: []),
            )
            .addWhereClause(
              IndexWhereClause.between(indexName: r'reviewedAt', lower: [], upper: [reviewedAt], includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> reviewedAtGreaterThan(
    DateTime reviewedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'reviewedAt', lower: [reviewedAt], includeLower: include, upper: []),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> reviewedAtLessThan(
    DateTime reviewedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(indexName: r'reviewedAt', lower: [], upper: [reviewedAt], includeUpper: include),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterWhereClause> reviewedAtBetween(
    DateTime lowerReviewedAt,
    DateTime upperReviewedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IndexWhereClause.between(
          indexName: r'reviewedAt',
          lower: [lowerReviewedAt],
          includeLower: includeLower,
          upper: [upperReviewedAt],
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension ReviewLogRecordQueryFilter on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QFilterCondition> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'cardKey',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'cardKey', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'cardKey', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'cardKey', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> cardKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'cardKey', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> difficultyAfterEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'difficultyAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> difficultyAfterGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'difficultyAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> difficultyAfterLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'difficultyAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> difficultyAfterBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'difficultyAfter',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> elapsedDaysEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'elapsedDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> elapsedDaysGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'elapsedDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> elapsedDaysLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'elapsedDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> elapsedDaysBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'elapsedDays',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'id', value: value));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'id', value: value));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> idLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'id', value: value));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'packId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'packId', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'packId', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> packIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'packId', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterEqualTo(
    CardPhase value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'phaseAfter', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterGreaterThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'phaseAfter',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterLessThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'phaseAfter', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterBetween(
    CardPhase lower,
    CardPhase upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'phaseAfter',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'phaseAfter', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'phaseAfter', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'phaseAfter', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'phaseAfter', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'phaseAfter', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseAfterIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'phaseAfter', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeEqualTo(
    CardPhase value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'phaseBefore', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeGreaterThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'phaseBefore',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeLessThan(
    CardPhase value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'phaseBefore',
          value: value,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeBetween(
    CardPhase lower,
    CardPhase upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'phaseBefore',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'phaseBefore', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'phaseBefore', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'phaseBefore', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'phaseBefore', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'phaseBefore', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> phaseBeforeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'phaseBefore', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingEqualTo(
    Rating value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingGreaterThan(
    Rating value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingLessThan(
    Rating value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingBetween(
    Rating lower,
    Rating upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'rating',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'rating', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'rating', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'rating', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> ratingIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'rating', value: ''));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> reviewedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'reviewedAt', value: value));
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> reviewedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'reviewedAt', value: value),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> reviewedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'reviewedAt', value: value),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> reviewedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'reviewedAt',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> scheduledDaysEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'scheduledDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> scheduledDaysGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'scheduledDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> scheduledDaysLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'scheduledDays', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> scheduledDaysBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'scheduledDays',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityAfterEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stabilityAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityAfterGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'stabilityAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityAfterLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'stabilityAfter', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityAfterBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stabilityAfter',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityBeforeEqualTo(
    double value, {
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'stabilityBefore', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityBeforeGreaterThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'stabilityBefore', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityBeforeLessThan(
    double value, {
    bool include = false,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'stabilityBefore', value: value, epsilon: epsilon),
      );
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterFilterCondition> stabilityBeforeBetween(
    double lower,
    double upper, {
    bool includeLower = true,
    bool includeUpper = true,
    double epsilon = Query.epsilon,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'stabilityBefore',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,

          epsilon: epsilon,
        ),
      );
    });
  }
}

extension ReviewLogRecordQueryObject on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QFilterCondition> {}

extension ReviewLogRecordQueryLinks on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QFilterCondition> {}

extension ReviewLogRecordQuerySortBy on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QSortBy> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByCardKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardKey', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByCardKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardKey', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByDifficultyAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficultyAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByDifficultyAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficultyAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByElapsedDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'elapsedDays', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByElapsedDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'elapsedDays', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPhaseAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPhaseAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPhaseBefore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseBefore', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByPhaseBeforeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseBefore', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rating', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rating', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByScheduledDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledDays', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByScheduledDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledDays', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByStabilityAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByStabilityAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByStabilityBefore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityBefore', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> sortByStabilityBeforeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityBefore', Sort.desc);
    });
  }
}

extension ReviewLogRecordQuerySortThenBy on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QSortThenBy> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByCardKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardKey', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByCardKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cardKey', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByDifficultyAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficultyAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByDifficultyAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'difficultyAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByElapsedDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'elapsedDays', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByElapsedDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'elapsedDays', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPhaseAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPhaseAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPhaseBefore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseBefore', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByPhaseBeforeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'phaseBefore', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByRating() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rating', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByRatingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'rating', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByReviewedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'reviewedAt', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByScheduledDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledDays', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByScheduledDaysDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'scheduledDays', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByStabilityAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityAfter', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByStabilityAfterDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityAfter', Sort.desc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByStabilityBefore() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityBefore', Sort.asc);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QAfterSortBy> thenByStabilityBeforeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stabilityBefore', Sort.desc);
    });
  }
}

extension ReviewLogRecordQueryWhereDistinct on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> {
  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByCardKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cardKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByDifficultyAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'difficultyAfter');
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByElapsedDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'elapsedDays');
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByPackId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'packId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByPhaseAfter({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'phaseAfter', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByPhaseBefore({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'phaseBefore', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByRating({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'rating', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByReviewedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'reviewedAt');
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByScheduledDays() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'scheduledDays');
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByStabilityAfter() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stabilityAfter');
    });
  }

  QueryBuilder<ReviewLogRecord, ReviewLogRecord, QDistinct> distinctByStabilityBefore() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stabilityBefore');
    });
  }
}

extension ReviewLogRecordQueryProperty on QueryBuilder<ReviewLogRecord, ReviewLogRecord, QQueryProperty> {
  QueryBuilder<ReviewLogRecord, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ReviewLogRecord, String, QQueryOperations> cardKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cardKey');
    });
  }

  QueryBuilder<ReviewLogRecord, double, QQueryOperations> difficultyAfterProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'difficultyAfter');
    });
  }

  QueryBuilder<ReviewLogRecord, double, QQueryOperations> elapsedDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'elapsedDays');
    });
  }

  QueryBuilder<ReviewLogRecord, String, QQueryOperations> packIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'packId');
    });
  }

  QueryBuilder<ReviewLogRecord, CardPhase, QQueryOperations> phaseAfterProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'phaseAfter');
    });
  }

  QueryBuilder<ReviewLogRecord, CardPhase, QQueryOperations> phaseBeforeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'phaseBefore');
    });
  }

  QueryBuilder<ReviewLogRecord, Rating, QQueryOperations> ratingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'rating');
    });
  }

  QueryBuilder<ReviewLogRecord, DateTime, QQueryOperations> reviewedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'reviewedAt');
    });
  }

  QueryBuilder<ReviewLogRecord, double, QQueryOperations> scheduledDaysProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'scheduledDays');
    });
  }

  QueryBuilder<ReviewLogRecord, double, QQueryOperations> stabilityAfterProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stabilityAfter');
    });
  }

  QueryBuilder<ReviewLogRecord, double, QQueryOperations> stabilityBeforeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stabilityBefore');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetDeckProgressRecordCollection on Isar {
  IsarCollection<DeckProgressRecord> get deckProgress => this.collection();
}

const DeckProgressRecordSchema = CollectionSchema(
  name: r'DeckProgress',
  id: 4544155795664234079,
  properties: {
    r'day': PropertySchema(id: 0, name: r'day', type: IsarType.string),
    r'packId': PropertySchema(id: 1, name: r'packId', type: IsarType.string),
    r'spokenCount': PropertySchema(id: 2, name: r'spokenCount', type: IsarType.long),
    r'todayCount': PropertySchema(id: 3, name: r'todayCount', type: IsarType.long),
    r'todayNew': PropertySchema(id: 4, name: r'todayNew', type: IsarType.long),
    r'totalReviews': PropertySchema(id: 5, name: r'totalReviews', type: IsarType.long),
    r'xp': PropertySchema(id: 6, name: r'xp', type: IsarType.long),
  },

  estimateSize: _deckProgressRecordEstimateSize,
  serialize: _deckProgressRecordSerialize,
  deserialize: _deckProgressRecordDeserialize,
  deserializeProp: _deckProgressRecordDeserializeProp,
  idName: r'isarId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _deckProgressRecordGetId,
  getLinks: _deckProgressRecordGetLinks,
  attach: _deckProgressRecordAttach,
  version: '3.4.1',
);

int _deckProgressRecordEstimateSize(DeckProgressRecord object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  {
    final value = object.day;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.packId.length * 3;
  return bytesCount;
}

void _deckProgressRecordSerialize(
  DeckProgressRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.day);
  writer.writeString(offsets[1], object.packId);
  writer.writeLong(offsets[2], object.spokenCount);
  writer.writeLong(offsets[3], object.todayCount);
  writer.writeLong(offsets[4], object.todayNew);
  writer.writeLong(offsets[5], object.totalReviews);
  writer.writeLong(offsets[6], object.xp);
}

DeckProgressRecord _deckProgressRecordDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = DeckProgressRecord();
  object.day = reader.readStringOrNull(offsets[0]);
  object.packId = reader.readString(offsets[1]);
  object.spokenCount = reader.readLong(offsets[2]);
  object.todayCount = reader.readLong(offsets[3]);
  object.todayNew = reader.readLong(offsets[4]);
  object.totalReviews = reader.readLong(offsets[5]);
  object.xp = reader.readLong(offsets[6]);
  return object;
}

P _deckProgressRecordDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readLong(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readLong(offset)) as P;
    case 6:
      return (reader.readLong(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _deckProgressRecordGetId(DeckProgressRecord object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _deckProgressRecordGetLinks(DeckProgressRecord object) {
  return [];
}

void _deckProgressRecordAttach(IsarCollection<dynamic> col, Id id, DeckProgressRecord object) {}

extension DeckProgressRecordQueryWhereSort on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QWhere> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension DeckProgressRecordQueryWhere on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QWhereClause> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhereClause> isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: isarId, upper: isarId));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhereClause> isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false))
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false));
      } else {
        return query
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false))
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false));
      }
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhereClause> isarIdGreaterThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: include));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhereClause> isarIdLessThan(
    Id isarId, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: include));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension DeckProgressRecordQueryFilter on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QFilterCondition> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(property: r'day'));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(property: r'day'));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'day',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'day', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'day', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'day', value: ''));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> dayIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'day', value: ''));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'isarId', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> isarIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> isarIdLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'packId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'packId', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'packId', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'packId', value: ''));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> packIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'packId', value: ''));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> spokenCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'spokenCount', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> spokenCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'spokenCount', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> spokenCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'spokenCount', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> spokenCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'spokenCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayCountEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'todayCount', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayCountGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'todayCount', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayCountLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'todayCount', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayCountBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'todayCount',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayNewEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'todayNew', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayNewGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'todayNew', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayNewLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'todayNew', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> todayNewBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'todayNew',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> totalReviewsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'totalReviews', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> totalReviewsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'totalReviews', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> totalReviewsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'totalReviews', value: value),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> totalReviewsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'totalReviews',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> xpEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'xp', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> xpGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'xp', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> xpLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'xp', value: value));
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterFilterCondition> xpBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'xp',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension DeckProgressRecordQueryObject on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QFilterCondition> {}

extension DeckProgressRecordQueryLinks on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QFilterCondition> {}

extension DeckProgressRecordQuerySortBy on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QSortBy> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'day', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'day', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortBySpokenCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spokenCount', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortBySpokenCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spokenCount', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTodayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayCount', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTodayCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayCount', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTodayNew() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayNew', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTodayNewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayNew', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTotalReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalReviews', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByTotalReviewsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalReviews', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> sortByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension DeckProgressRecordQuerySortThenBy on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QSortThenBy> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByDay() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'day', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByDayDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'day', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByPackId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByPackIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'packId', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenBySpokenCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spokenCount', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenBySpokenCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'spokenCount', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTodayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayCount', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTodayCountDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayCount', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTodayNew() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayNew', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTodayNewDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'todayNew', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTotalReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalReviews', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByTotalReviewsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'totalReviews', Sort.desc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.asc);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QAfterSortBy> thenByXpDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'xp', Sort.desc);
    });
  }
}

extension DeckProgressRecordQueryWhereDistinct on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> {
  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByDay({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'day', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByPackId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'packId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctBySpokenCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'spokenCount');
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByTodayCount() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'todayCount');
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByTodayNew() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'todayNew');
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByTotalReviews() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'totalReviews');
    });
  }

  QueryBuilder<DeckProgressRecord, DeckProgressRecord, QDistinct> distinctByXp() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'xp');
    });
  }
}

extension DeckProgressRecordQueryProperty on QueryBuilder<DeckProgressRecord, DeckProgressRecord, QQueryProperty> {
  QueryBuilder<DeckProgressRecord, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<DeckProgressRecord, String?, QQueryOperations> dayProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'day');
    });
  }

  QueryBuilder<DeckProgressRecord, String, QQueryOperations> packIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'packId');
    });
  }

  QueryBuilder<DeckProgressRecord, int, QQueryOperations> spokenCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'spokenCount');
    });
  }

  QueryBuilder<DeckProgressRecord, int, QQueryOperations> todayCountProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'todayCount');
    });
  }

  QueryBuilder<DeckProgressRecord, int, QQueryOperations> todayNewProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'todayNew');
    });
  }

  QueryBuilder<DeckProgressRecord, int, QQueryOperations> totalReviewsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'totalReviews');
    });
  }

  QueryBuilder<DeckProgressRecord, int, QQueryOperations> xpProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'xp');
    });
  }
}

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetSettingRecordCollection on Isar {
  IsarCollection<SettingRecord> get settings => this.collection();
}

const SettingRecordSchema = CollectionSchema(
  name: r'Setting',
  id: 2542600759502230801,
  properties: {
    r'key': PropertySchema(id: 0, name: r'key', type: IsarType.string),
    r'value': PropertySchema(id: 1, name: r'value', type: IsarType.string),
  },

  estimateSize: _settingRecordEstimateSize,
  serialize: _settingRecordSerialize,
  deserialize: _settingRecordDeserialize,
  deserializeProp: _settingRecordDeserializeProp,
  idName: r'isarId',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _settingRecordGetId,
  getLinks: _settingRecordGetLinks,
  attach: _settingRecordAttach,
  version: '3.4.1',
);

int _settingRecordEstimateSize(SettingRecord object, List<int> offsets, Map<Type, List<int>> allOffsets) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.key.length * 3;
  bytesCount += 3 + object.value.length * 3;
  return bytesCount;
}

void _settingRecordSerialize(
  SettingRecord object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.key);
  writer.writeString(offsets[1], object.value);
}

SettingRecord _settingRecordDeserialize(Id id, IsarReader reader, List<int> offsets, Map<Type, List<int>> allOffsets) {
  final object = SettingRecord();
  object.key = reader.readString(offsets[0]);
  object.value = reader.readString(offsets[1]);
  return object;
}

P _settingRecordDeserializeProp<P>(IsarReader reader, int propertyId, int offset, Map<Type, List<int>> allOffsets) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _settingRecordGetId(SettingRecord object) {
  return object.isarId;
}

List<IsarLinkBase<dynamic>> _settingRecordGetLinks(SettingRecord object) {
  return [];
}

void _settingRecordAttach(IsarCollection<dynamic> col, Id id, SettingRecord object) {}

extension SettingRecordQueryWhereSort on QueryBuilder<SettingRecord, SettingRecord, QWhere> {
  QueryBuilder<SettingRecord, SettingRecord, QAfterWhere> anyIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension SettingRecordQueryWhere on QueryBuilder<SettingRecord, SettingRecord, QWhereClause> {
  QueryBuilder<SettingRecord, SettingRecord, QAfterWhereClause> isarIdEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: isarId, upper: isarId));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterWhereClause> isarIdNotEqualTo(Id isarId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false))
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false));
      } else {
        return query
            .addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: false))
            .addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: false));
      }
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterWhereClause> isarIdGreaterThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.greaterThan(lower: isarId, includeLower: include));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterWhereClause> isarIdLessThan(Id isarId, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.lessThan(upper: isarId, includeUpper: include));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterWhereClause> isarIdBetween(
    Id lowerIsarId,
    Id upperIsarId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerIsarId,
          includeLower: includeLower,
          upper: upperIsarId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension SettingRecordQueryFilter on QueryBuilder<SettingRecord, SettingRecord, QFilterCondition> {
  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> isarIdEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'isarId', value: value));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> isarIdGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> isarIdLessThan(Id value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(include: include, property: r'isarId', value: value));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> isarIdBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'isarId',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'key',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'key', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'key', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'key', value: ''));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> keyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'key', value: ''));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(include: include, property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(include: include, property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'value',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
          caseSensitive: caseSensitive,
        ),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.startsWith(property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.endsWith(property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueContains(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.contains(property: r'value', value: value, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueMatches(
    String pattern, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.matches(property: r'value', wildcard: pattern, caseSensitive: caseSensitive),
      );
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(property: r'value', value: ''));
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterFilterCondition> valueIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(property: r'value', value: ''));
    });
  }
}

extension SettingRecordQueryObject on QueryBuilder<SettingRecord, SettingRecord, QFilterCondition> {}

extension SettingRecordQueryLinks on QueryBuilder<SettingRecord, SettingRecord, QFilterCondition> {}

extension SettingRecordQuerySortBy on QueryBuilder<SettingRecord, SettingRecord, QSortBy> {
  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> sortByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> sortByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> sortByValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'value', Sort.asc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> sortByValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'value', Sort.desc);
    });
  }
}

extension SettingRecordQuerySortThenBy on QueryBuilder<SettingRecord, SettingRecord, QSortThenBy> {
  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByIsarId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.asc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByIsarIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isarId', Sort.desc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.asc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'key', Sort.desc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByValue() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'value', Sort.asc);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QAfterSortBy> thenByValueDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'value', Sort.desc);
    });
  }
}

extension SettingRecordQueryWhereDistinct on QueryBuilder<SettingRecord, SettingRecord, QDistinct> {
  QueryBuilder<SettingRecord, SettingRecord, QDistinct> distinctByKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'key', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<SettingRecord, SettingRecord, QDistinct> distinctByValue({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'value', caseSensitive: caseSensitive);
    });
  }
}

extension SettingRecordQueryProperty on QueryBuilder<SettingRecord, SettingRecord, QQueryProperty> {
  QueryBuilder<SettingRecord, int, QQueryOperations> isarIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isarId');
    });
  }

  QueryBuilder<SettingRecord, String, QQueryOperations> keyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'key');
    });
  }

  QueryBuilder<SettingRecord, String, QQueryOperations> valueProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'value');
    });
  }
}
