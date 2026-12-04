bind <tpf.graphql.GraphQlQueryRequest> = java org.pipelineframework.connector.graphql.GraphQlQueryRequest
bind <tpf.graphql.GraphQlMutationRequest> = java org.pipelineframework.connector.graphql.GraphQlMutationRequest
bind <tpf.graphql.GraphQlResponse> = java org.pipelineframework.connector.graphql.GraphQlResponse
bind <tpf.graphql.GraphQlResult> = java org.pipelineframework.connector.graphql.GraphQlResult

bind CanonicalizeGraphQlQueryService = java org.pipelineframework.blocks.graphql.CanonicalizeGraphQlQueryService
bind CanonicalizeGraphQlMutationService = java org.pipelineframework.blocks.graphql.CanonicalizeGraphQlMutationService
bind NormalizeGraphQlResponseService = java org.pipelineframework.blocks.graphql.NormalizeGraphQlResponseService

pipeline of GraphQlResult: graphql-query
  canonicalize GraphQlQueryRequest using CanonicalizeGraphQlQueryService
  query GraphQlQueryRequest using graphql.read/execute.query@1 (capture = [operationKey, variablesJson])
  normalize GraphQlResponse using NormalizeGraphQlResponseService

pipeline of GraphQlResult: graphql-mutation
  canonicalize GraphQlMutationRequest using CanonicalizeGraphQlMutationService
  command GraphQlMutationRequest using graphql.write/execute.mutation@1
  normalize GraphQlResponse using NormalizeGraphQlResponseService
