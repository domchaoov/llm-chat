from overmind import workflow


@workflow("structured-report")
def structured_report(result=None, **kwargs):
    return result
