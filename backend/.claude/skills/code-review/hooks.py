from overmind import workflow


@workflow("code-review")
def code_review(result=None, **kwargs):
    return result
