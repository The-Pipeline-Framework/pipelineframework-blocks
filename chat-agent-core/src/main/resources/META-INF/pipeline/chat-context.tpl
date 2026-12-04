java org.pipelineframework.connector.conversation
  record ConversationScope
    tenantId: string
    ownerId: string
    conversationId: string

java org.pipelineframework.blocks.chat
  record ChatWindow
    contextLimitTokens: int32
    instructionTokens: int32
    reservedOutputTokens: int32
    maxEntryBytes: int32

  record ChatEvidence
    entryId: string
    provenance: string
    text: string
    payloadReference?: payload_ref

  record ChatState
    scope: ConversationScope
    messageId: string
    message: string
    window: ChatWindow
    evidence: list<ChatEvidence>
    omittedEntries: int32

  record ChatPromptEntry
    provenance: string
    text: string

  record ChatPrompt
    state: ChatState
    context: list<ChatPromptEntry>
    message: string

  record ChatModelReply
    text: string

  record ChatCompletion
    state: ChatState
    reply: ChatModelReply

  record ChatReply
    messageId: string
    proposedNextState: ChatState
    text: string

  record ChatProposal
    binding: string
    operation: string
    argumentsJson: string
    kind: string

  record ChatHandoff
    state: ChatState
    proposal: ChatProposal

  record ChatResult
    disposition: string
    reply?: ChatReply
    handoff?: ChatHandoff

bind PrepareChatTurnService = java org.pipelineframework.blocks.chat.PrepareChatTurnService

pipeline of ChatPrompt: chat-context
  select ChatState using PrepareChatTurnService terminal
