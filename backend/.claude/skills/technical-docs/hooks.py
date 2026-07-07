from overmind import workflow


@workflow("technical-docs")
def technical_docs(result=None, **kwargs):
    return result
