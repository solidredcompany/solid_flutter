import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

MemoryImage? base64ToMemoryImage(String? string) {
  if (string == null) {
    return null;
  }
  return MemoryImage(base64Decode(string));
}

String? memoryImageToBase64(MemoryImage? image) {
  if (image == null) {
    return null;
  }
  return base64Encode(image.bytes);
}

int? stringToInt(String? string) {
  if (string == null) {
    return null;
  }
  return int.parse(string);
}

String dateTimeToUtcString(DateTime dateTime) {
  return dateTime.toUtc().toIso8601String();
}

DateTime utcStringToDateTime(String string) {
  return DateTime.parse(string).toLocal();
}

String? nullableDateTimeToUtcString(DateTime? dateTime) {
  if (dateTime == null) {
    return null;
  }
  return dateTime.toUtc().toIso8601String();
}

DateTime? nullableUtcStringToDateTime(String? string) {
  if (string == null) {
    return null;
  }
  return DateTime.parse(string).toLocal();
}

String headersToString(Headers headers) {
  return jsonEncode(headers.map);
}

Headers stringToHeaders(String string) {
  return Headers.fromMap(
    Map<String, List<dynamic>>.from(
      jsonDecode(string),
    ).map(
      (k, v) => MapEntry(k, List<String>.from(v)),
    ),
  );
}

/// Converts a [DateTime] to and from a iso8601 string.
///
/// When converting to a string, the time is assumed to be the local timezone
/// unless explicitly specified otherwise (`isUtc` of [DateTime]), and coverted
/// to UTC.
///
/// When converting from a string, the time is converted to the local timezone,
/// taking into account the timezone specified in the string. If no timezone is
/// specified, the time is assumed to be in the local timezone.
class DateTimeConverter implements JsonConverter<DateTime, String> {
  const DateTimeConverter();

  @override
  DateTime fromJson(String json) {
    return DateTime.parse(json).toLocal();
  }

  @override
  String toJson(DateTime dateTime) {
    return dateTime.toUtc().toIso8601String();
  }
}

/// Converts a nullable [DateTime] to and from a iso8601 string.
///
/// When converting to a string, the time is assumed to be the local timezone
/// unless explicitly specified otherwise (`isUtc` of [DateTime]), and coverted
/// to UTC.
///
/// When converting from a string, the time is converted to the local timezone,
/// taking into account the timezone specified in the string. If no timezone is
/// specified, the time is assumed to be in the local timezone.
class NullableDateTimeConverter implements JsonConverter<DateTime?, String?> {
  const NullableDateTimeConverter();

  @override
  DateTime? fromJson(String? json) {
    if (json == null) {
      return null;
    }

    return DateTime.parse(json).toLocal();
  }

  @override
  String? toJson(DateTime? dateTime) {
    if (dateTime == null) {
      return null;
    }

    return dateTime.toUtc().toIso8601String();
  }
}

class NullableTimestampConverter extends JsonConverter<DateTime?, Timestamp?> {
  const NullableTimestampConverter();

  @override
  DateTime? fromJson(Timestamp? json) {
    if (json == null) {
      return null;
    }

    return json.toDate();
  }

  @override
  Timestamp? toJson(DateTime? object) {
    if (object == null) {
      return null;
    }

    return Timestamp.fromDate(object);
  }
}

class TimestampConverter extends JsonConverter<DateTime, Timestamp> {
  const TimestampConverter();

  @override
  DateTime fromJson(Timestamp json) {
    return json.toDate();
  }

  @override
  Timestamp toJson(DateTime object) {
    return Timestamp.fromDate(object);
  }
}

/// Converts a map of [String] and [Timestamp]? to a map of [String] and [DateTime]?
///
/// Due to how Firestore returns maps, the type of the values has to be of type `dynamic`,
/// but in practice, the values must always be of type [Timestamp].
class NullableTimestampMapConverter extends JsonConverter<Map<String, DateTime?>, Map<String, dynamic>> {
  const NullableTimestampMapConverter();

  @override
  Map<String, DateTime?> fromJson(Map<String, dynamic> json) {
    assert(json.values.every((element) => element is Timestamp?), 'All values must be of type Timestamp');

    return json.map(
      (key, value) => MapEntry(
        key,
        (value as Timestamp?)?.toDate(),
      ),
    );
  }

  @override
  Map<String, dynamic> toJson(Map<String, DateTime?> object) {
    return object.map(
      (key, value) => MapEntry(
        key,
        value == null ? null : Timestamp.fromDate(value),
      ),
    );
  }
}
