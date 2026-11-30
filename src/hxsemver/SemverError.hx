package hxsemver;

enum SemverError {
	EmptyInput;
	InvalidFormat(reason:String);
	LeadingZero(part:String);
	InvalidCharacter(charCode:Int, position:Int);
	EmptyIdentifier(context:String);
	InvalidRange(reason:String);
	InvalidReleaseType(releaseType:String);
}

enum Result<T, E> {
	Ok(value:T);
	Err(error:E);
}

enum Option<T> {
	Some(value:T);
	None;
}
