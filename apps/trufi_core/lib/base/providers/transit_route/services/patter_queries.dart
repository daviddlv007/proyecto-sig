const String allPatterns = r'''
 {
  patterns{
    id
    name
    code
    route{
      longName
      shortName
      color
      mode
      textColor
    }
  }
}
''';

const String dataPattern = r'''
 query parking(
   $id: String!
 ) {
  pattern(
    id:$id
  ){
    id
    name
    code
    route{
      longName
      shortName
      color
      mode
      textColor
    }
    geometry{
      lat
      lon
    }
    stops{
      name
      lat
      lon
    }
  }
}
''';
