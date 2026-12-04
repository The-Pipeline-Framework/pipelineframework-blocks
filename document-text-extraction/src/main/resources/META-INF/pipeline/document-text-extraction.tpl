java org.pipelineframework.blocks.document
  record DocumentFile
    sourceId: string
    fileName: string
    contentType: string
    content: payload_ref
    mapping file to MaterializedDocument (fields = [sourceId, fileName, contentType, content], maxBytes = 10485760)

  record ExtractionDiagnostics
    format: string
    selectedBy: string
    contentType: string
    inputBytes: int64
    extractedCharacters: int32
    notes: list<string>

  record ExtractedDocument
    sourceId: string
    text: string
    diagnostics: ExtractionDiagnostics

bind ExtractDocumentTextService = java org.pipelineframework.blocks.document.ExtractDocumentTextService

pipeline of ExtractedDocument: document-text-extraction
  extract DocumentFile using ExtractDocumentTextService (java = (input = MaterializedDocument, output = ExtractedDocument))
