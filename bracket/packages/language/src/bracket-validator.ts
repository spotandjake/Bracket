import type { ValidationAcceptor, ValidationChecks } from "langium";
import type { BracketAstType, ComponentDeclaration } from "./generated/ast.js";
import type { BracketServices } from "./bracket-module.js";

/**
 * Register custom validation checks.
 */
export function registerValidationChecks(services: BracketServices) {
  const registry = services.validation.ValidationRegistry;
  const validator = services.validation.BracketValidator;
  const checks: ValidationChecks<BracketAstType> = {
    ComponentDeclaration: validator.checkComponentStartsWithCapital
  };
  registry.register(checks, validator);
}

/**
 * Implementation of custom validations.
 */
export class BracketValidator {
  checkComponentStartsWithCapital(
    component: ComponentDeclaration,
    accept: ValidationAcceptor,
  ): void {
    if (component.id !== undefined) {
      const firstChar = component.id.substring(0, 1);
      if (firstChar.toUpperCase() !== firstChar) {
        accept("warning", "Component id should start with a capital.", {
          node: component,
          property: "id",
        });
      }
    }
  }
}
