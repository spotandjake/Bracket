grammar Bracket

entry Model: body=(ComponentDeclaration | ModuleDeclaration);

// ╔══════════════════════════════════════════════════════════════╗
// ║                      PROGRAM STRUCTURE                       ║
// ╚══════════════════════════════════════════════════════════════╝
ComponentDeclaration:
    'component' id=QualifiedIdentifier '{'
        body=ComponentBody?
    '}';

ComponentBody: exposed='expose'? (content+=ComponentDeclaration | content+=ModuleDeclaration);

ModuleDeclaration:
    'module' id=QualifiedIdentifier '{'
        body=ModuleBody?
    '}';
ModuleBody: (content+=TopLevelStatement)+;

// ╔══════════════════════════════════════════════════════════════╗
// ║                         MODULE BODY                          ║
// ╚══════════════════════════════════════════════════════════════╝

// Top Level Statements
// TODO: Handle And In Declarations
// TODO: Add include statements, more expose syntax, expressions
// TODO: Ensure declarators are attached to blocks
TopLevelStatement:
    ModuleDeclaration
  | 'expose' ModuleDeclaration
  | LetDeclaration
  | 'expose' LetDeclaration
  | TypeDeclaration
  | 'expose' TypeDeclaration
  | '@' SimpleIdentifier
  | FromStatement;

FromStatement: 'from' module=QualifiedIdentifier 'include' id=SimpleIdentifier ('as' alias=SimpleIdentifier)?;
LetDeclaration: 'let' id=SimpleIdentifier '=' expression=Expression;
TypeDeclaration: content=(SimpleTypeDeclaration | RecordTypeDeclaration | EnumTypeDeclaration);

// Types
// TODO: Introduce constraints
// TODO: Support inline record variants
// TODO: Support more complex type expressions (e.g. function types, union types, etc.)
SimpleTypeDeclaration: 'type' id=TypePattern '=' type=TypeExpression;
RecordTypeDeclaration: 'record' id=TypePattern '{' fields+=RecordFieldDeclaration (',' fields+=RecordFieldDeclaration)* '}';
RecordFieldDeclaration: id=SimpleIdentifier ':' type=TypeExpression;
EnumTypeDeclaration: 'enum' id=TypePattern '{' variants+=EnumVariantDeclaration (',' variants+=EnumVariantDeclaration)*'}';
EnumVariantDeclaration: id=QualifiedIdentifier ('(' types+=TypeExpression (',' types+=TypeExpression)* ')')?;

TypePattern: name=QualifiedIdentifier '<' simpleIdentifiers+=SimpleIdentifier (',' simpleIdentifiers+=SimpleIdentifier)* '>';

TypeExpression: 
  (QualifiedIdentifier
  | SimpleIdentifier
  | QualifiedIdentifier '<' typeExpressions+=TypeExpression (',' typeExpressions+=TypeExpression)* '>') ('where' constraints+=TypeConstraint (',' constraints+=TypeConstraint)*)?;
TypeConstraint: Expression;

// TODO: Expressions
Expression: CallExpression;
CallExpression:
  callee=AccessExpression ('(' arguments+=Expression (',' arguments+=Expression)* ')')*;
AccessExpression:
  object=SimpleExpression ('.' property+=SimpleIdentifier)*;
SimpleExpression: 
  ParenthesizedExpression |
  BlockExpression |
  IfExpression |
  MatchExpression |
  ForExpression |
  WhileExpression |
  ReturnExpression |
  Literal |
  SimpleIdentifier
  | LetDeclaration
  | WhereExpression
  | AssertExpression;

// Parenthesized Expression
ParenthesizedExpression:
  '(' expression=Expression ')';
// Block Expression
BlockExpression:
  '{' expressions+=Expression* '}';
// If Expression
IfExpression:
  'if' '(' condition=Expression ')' thenBranch=Expression ('else' elseBranch=Expression)?;
// Match Expression
MatchExpression:
  'match' '(' expression=Expression ')' '{'
    cases+=MatchCase (',' cases+=MatchCase)*
  '}';
MatchCase:
  pattern=Pattern '=>' expression=Expression;
// for loop expression
ForExpression:
  'for' '(' initializer=Expression ';' condition=Expression ';' increment=Expression ')' body=Expression;
// while loop expression
WhileExpression:
  'while' '(' condition=Expression ')' body=Expression;
// Return expression
ReturnExpression:
  'return' expression=Expression;
// TODO: Break expression
// TODO: Continue expression
// TODO: Math Expressions
// TODO: Comparison Expressions
// TODO: Logical Expressions
// TODO: Access Expressions
// TODO: Call Expressions
// TODO: Assignment Expressions
// TODO: let Expressions
// Where Expression
WhereExpression:
  '@where' constraints+=TypeConstraint (',' constraints+=TypeConstraint)*;
// Assert Expression
AssertExpression:
  'assert' expression=Expression;

// TODO: patterns
Pattern:
  SimplePattern (
    '(' patternFields+=PatternField (',' patternFields+=PatternField)* ')' |
    '{' patternFields+=PatternField (',' patternFields+=PatternField)* '}'
  ) ('|' pattern=Pattern)?;
SimplePattern:
  SimpleIdentifier |
  QualifiedIdentifier |
  Literal;
PatternField:
  id=SimpleIdentifier ':' pattern=Pattern;

// TODO: Literals
Literal:
  value=(
    Boolean |
    Integer |
    Float |
    String |
    Character |
    FunctionLiteral
  );

FunctionLiteral: 'func' parameters=ParameterList (':' returnType=TypeExpression)? '=>' body=Expression;
ParameterList: '(' parameters+=Parameter (',' parameters+=Parameter)* ')';
Parameter: 'mut'? id=SimpleIdentifier (':' type=TypeExpression)?;

// ╔══════════════════════════════════════════════════════════════╗
// ║                           TOKENS                             ║
// ╚══════════════════════════════════════════════════════════════╝
terminal QualifiedIdentifier: /[A-Z][\w_]*/; // TODO: Is this right
terminal SimpleIdentifier: /[_a-z][\w_]*/; // TODO: Is this right

terminal Boolean returns boolean: /true|false/;
// TODO: Support more options
terminal Integer returns number: /[0-9]+/;
terminal Float returns number: /[0-9]+\.[0-9]+/;
terminal String: /"(\\.|[^"\\])*"/;
terminal Character: /'(\\.|[^'\\])'/;

hidden terminal NL: /(\r?\n)+/;
hidden terminal WS: /[ \t]+/;
hidden terminal COMMENT: /\/\/[^\n\r]*/;
hidden terminal ML_COMMENT: /\/\*[\s\S]*?\*\//;
hidden terminal DOC_COMMENT: /\/\*\*[\s\S]*?\*\//;

// Type Universe
  // Refinement Universe
    // Value Universe