
Function :: struct {
    name: string;
	overloads: [..] Overload;
}

Overload :: struct {
	returns: [..] string;
	parameters: [..] Parameter;
}

Parameter :: struct {
	name: string;
	type: string;
}

functions: [..] Function;

finish :: () {
	builder: String_Builder;
	
	start := "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n<NotepadPlus>\n<AutoComplete language=\"jai\">\n<Environment ignoreCase=\"no\" startFunc=\"(\" stopFunc=\")\" paramSeparator=\",\" />\n";
	print_to_builder(*builder, start);

	for function: functions {
		print_to_builder(*builder, "<KeyWord name=\"%\" func=\"yes\" >\n", function.name);
	
		for overload: function.overloads {
			print_to_builder(*builder, "<Overload retVal=\"");
			for overload.returns {
				print_to_builder(*builder, it);
			}
			print_to_builder(*builder, "\" >\n");

			for overload.parameters {
				print_to_builder(*builder, "<Param name=\"%: ", it.name);
				print_to_builder(*builder, it.type);
				print_to_builder(*builder, "\" />\n");
			}

			print_to_builder(*builder, "</Overload>\n");
		}
		
		print_to_builder(*builder, "</KeyWord>\n");
	}
	
	print_to_builder(*builder, "</AutoComplete>\n</NotepadPlus>\n");
	write_entire_file("jai.xml", builder_to_string(*builder));
	print("Wrote % function completions.\n", functions.count);

	for function: functions {
		for overload: function.overloads {
			array_free(overload.returns);
			array_free(overload.parameters);
		}
		array_free(function.overloads);
	}
	array_free(functions);
}

/*

Function :: struct {
    name: string;
	overloads: [..] Overload;
}

Overload :: struct {
	returns: [..] string;
	parameters: [..] Parameter;
}

Parameter :: struct {
	name: string;
	type: string;
}
*/

find_or_create_function_by_name :: (name: string) -> *Function {
	for *function: functions {
		if function.name == name  return function;
	}
	array_add(*functions, .{name = name});
	return *functions[functions.count - 1];
}

process_message :: (message: *Message) {
	if message.kind == .TYPECHECKED {
		tc := cast(*Message_Typechecked) message;

		for tc: tc.declarations {
            decl := tc.expression;

			if decl.expression {
				if decl.expression.kind == .PROCEDURE_HEADER {
					builder: String_Builder;
					header_decl := cast(*Code_Procedure_Header) decl.expression;

					function := find_or_create_function_by_name(header_decl.name);

					overload: Overload;
	
					for header_decl.returns {
						print_type_to_builder(*builder, it.type);
						array_add(*overload.returns, builder_to_string(*builder));
					}

					for header_decl.arguments {
						print_type_to_builder(*builder, it.type);
						array_add(*overload.parameters, .{name = it.name, type = builder_to_string(*builder)});
					}
					
					array_add(*function.overloads, overload);
				}
			}
		}
	} else if message.kind == .COMPLETE {
		finish();
	}
}

#import "Compiler";
#import "String";
#import "IntroSort";
#import "File";
#import "Basic";
