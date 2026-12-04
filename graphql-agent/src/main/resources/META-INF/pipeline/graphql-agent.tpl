bind <tpf.llm.AgentCall> = java org.pipelineframework.blocks.graphql.agent.AgentCall
bind <tpf.connector.OperationObservation> = java org.pipelineframework.blocks.graphql.agent.OperationObservation

bind PrepareGraphQlAgentTurnService = java org.pipelineframework.blocks.graphql.agent.PrepareGraphQlAgentTurnService
bind ReduceGraphQlAgentObservationService = java org.pipelineframework.blocks.graphql.agent.ReduceGraphQlAgentObservationService

java org.pipelineframework.connector.graphql
  record GraphQlQueryRequest
    operationKey: string
    variablesJson: <tpf.graphql.GraphQlVariablesJson>

  record GraphQlMutationRequest
    operationKey: string
    effectKey: string
    variablesJson: <tpf.graphql.GraphQlVariablesJson>

  record GraphQlResponse
    data?: <tpf.graphql.GraphQlDataJson>
    errors: list<<tpf.graphql.GraphQlError>>

java org.pipelineframework.blocks.graphql.agent
  record GraphQlAgentOperation
    operationKey: string
    kind: string
    description: string
    variablesGuide: string

  record GraphQlAgentOperationGuide
    operations: list<GraphQlAgentOperation>

  record GraphQlAgentObservation
    turn: int32
    operationKey: string
    kind: string
    variablesJson: <tpf.graphql.GraphQlVariablesJson>
    outcome: string
    code: string
    dataJson: string
    errors: list<<tpf.graphql.GraphQlError>>

  record GraphQlAgentState
    objective: string
    operationGuide: GraphQlAgentOperationGuide
    effectScope: string
    maxTurns: int32
    turn: int32
    history: list<GraphQlAgentObservation>

  record GraphQlAgentTurn
    state: GraphQlAgentState
    nextEffectKey: string

  record GraphQlAgentCompletion
    summary: string

  union GraphQlAgentDecision
    call: AgentCall
    complete: GraphQlAgentCompletion

  union GraphQlAgentTurnGate
    ready: GraphQlAgentTurn
    complete: GraphQlAgentCompletion

  union GraphQlAgentProgress
    recur: GraphQlAgentState
    complete: GraphQlAgentCompletion

pipeline of GraphQlAgentCompletion: graphql-agent
  prepare GraphQlAgentState using PrepareGraphQlAgentTurnService
  match GraphQlAgentTurnGate
    ready:
      query GraphQlAgentTurn using llm.decide/decide@1 (
        config = (
          instructions = "Select one persisted GraphQL operation by key, or complete. Never invent GraphQL documents, endpoints, credentials, headers, tenants, accounts, effect keys, or authority.",
          modelInputExcludes = [state.effectScope, nextEffectKey],
          callContext = (state = state)
        ),
        callables = (
          graphql_query = (using = graphql.read, operation = execute.query, operationVersion = 1, kind = query, input = GraphQlQueryRequest),
          graphql_mutation = (using = graphql.write, operation = execute.mutation, operationVersion = 1, kind = command, input = GraphQlMutationRequest, trustedArguments = (effectKey = nextEffectKey))
        )
      ) as "Decide GraphQL operation"
      match GraphQlAgentDecision
        call:
          dynamic AgentCall using "Decide GraphQL operation"
          reduce OperationObservation using ReduceGraphQlAgentObservationService
          match GraphQlAgentProgress
            recur:
              pipeline GraphQlAgentState using self
            complete: terminal
        complete: terminal
    complete: terminal
