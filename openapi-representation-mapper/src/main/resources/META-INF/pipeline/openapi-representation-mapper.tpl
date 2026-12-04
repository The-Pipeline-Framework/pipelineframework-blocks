java org.pipelineframework.blocks.openapi.mapping
  record OpenApiMappingState
    operationIdentity: string
    direction: string
    sourceSchemaJson: string
    targetSchemaJson: string
    sourceSchemaFingerprint: string
    targetSchemaFingerprint: string
    diagnostics: list<string>
    turn: int32
    maxTurns: int32

  record OpenApiMappingTurn
    state: OpenApiMappingState
    sourceSchemaJson: string
    targetSchemaJson: string
    diagnostics: list<string>

  record OpenApiMappingCandidate
    state: OpenApiMappingState
    mappingOptionsJson: string

  record OpenApiRepresentationMappingProposal
    operationIdentity: string
    direction: string
    sourceSchemaFingerprint: string
    targetSchemaFingerprint: string
    mappingOptionsJson: string
    valid: bool
    diagnostics: list<string>
    turns: int32

  union OpenApiMappingTurnGate
    ready: OpenApiMappingTurn
    complete: OpenApiRepresentationMappingProposal

  union OpenApiMappingProgress
    recur: OpenApiMappingState
    complete: OpenApiRepresentationMappingProposal

bind PrepareOpenApiMappingTurnService = java org.pipelineframework.blocks.openapi.mapping.PrepareOpenApiMappingTurnService
bind ValidateOpenApiMappingProposalService = java org.pipelineframework.blocks.openapi.mapping.ValidateOpenApiMappingProposalService

pipeline of OpenApiRepresentationMappingProposal: openapi-representation-mapper
  prepare OpenApiMappingState using PrepareOpenApiMappingTurnService
  match OpenApiMappingTurnGate
    ready:
      query OpenApiMappingTurn using mapping.model/decide@1 (
        config = (
          instructions = "Return only a JSON string containing bounded http.client representation mapping options for the visible source and target schemas. Use named record paths only; do not emit scripts, expressions, JSONPath, endpoints, credentials, or runtime configuration.",
          modelInputExcludes = [state],
          completion = (field = mappingOptionsJson, state = state)
        )
      )
      validate OpenApiMappingCandidate using ValidateOpenApiMappingProposalService
      match OpenApiMappingProgress
        recur:
          pipeline OpenApiMappingState using self
        complete: terminal
    complete: terminal
